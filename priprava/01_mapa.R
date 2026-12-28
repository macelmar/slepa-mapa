# 01_mapa.R
# Z hranic geomorfologických jednotek ČÚZK vyrobí mapa-data.js pro aplikaci.
# Spuštění z kořene projektu: Rscript priprava/01_mapa.R
#
# Zdroj: ČÚZK, služba GeomorfologickeJednotky, licence CC BY 4.0
#   https://ags.cuzk.gov.cz/arcgis/rest/services/GeomorfologickeJednotky/MapServer
#   vrstva 39 = celky, vrstva 35 = podcelky, staženo 2026-12-28, EPSG:32633,
#   zjednodušeno serverem na 60 m (maxAllowableOffset=60)

# Bez UTF-8 by R zapsal "Hrub<c3><bd> Jeseník". Rscript se tu spouští v locale "C",
# proto se nastaví hned na začátku, ještě před texty s diakritikou.
invisible(Sys.setlocale("LC_CTYPE", "en_US.UTF-8"))
stopifnot(l10n_info()[["UTF-8"]])

library(sf)
library(jsonlite)
library(here)

# ---- 1. Načtení ---------------------------------------------------------------
# Čekáme 94 celků a 254 podcelků.
celky      <- st_read(here("priprava", "data_raw", "celky.geojson"), quiet = TRUE)
podcelky_1 <- st_read(here("priprava", "data_raw", "podcelky_1.geojson"), quiet = TRUE)
podcelky_2 <- st_read(here("priprava", "data_raw", "podcelky_2.geojson"), quiet = TRUE)

jednotky <- rbind(
  st_sf(kod = celky$CELEK_K,         geometry = st_geometry(celky)),
  st_sf(kod = podcelky_1$PODCELEK_K, geometry = st_geometry(podcelky_1)),
  st_sf(kod = podcelky_2$PODCELEK_K, geometry = st_geometry(podcelky_2))
)
# Souřadnice jsou v UTM 33N, GeoJSON to ale neuvádí a sf předpokládá WGS 84.
jednotky <- suppressWarnings(st_set_crs(jednotky, 32633))
jednotky <- st_make_valid(jednotky)
cat("celky:", nrow(celky), " podcelky:", nrow(podcelky_1) + nrow(podcelky_2), "\n")

# ---- 2. Seznam pohoří ---------------------------------------------------------
# kody  = z jakých jednotek se pohoří skládá
# mn    = množné číslo (Krkonoše jsou / Šumava je)
# Pořadí = pořadí kreslení; Českomoravská vrchovina musí být první.
pohori <- list(
  list(nazev = "Českomoravská vrchovina", mn = FALSE, kody = c("02C1", "02C2", "02C4B", "02C5", "02C6", "02C7")),
  list(nazev = "Žďárské vrchy",           mn = TRUE,  kody = "02C4A"),
  list(nazev = "Železné hory",            mn = TRUE,  kody = "02C3"),
  list(nazev = "Český les",               mn = FALSE, kody = "01A1"),
  list(nazev = "Šumava",                  mn = FALSE, kody = "01B1"),
  list(nazev = "Novohradské hory",        mn = TRUE,  kody = "01B3"),
  list(nazev = "Drahanská vrchovina",     mn = FALSE, kody = "02D3"),
  list(nazev = "Smrčiny",                 mn = TRUE,  kody = "03A1"),
  list(nazev = "Krušné hory",             mn = TRUE,  kody = "03A2"),
  list(nazev = "Doupovské hory",          mn = TRUE,  kody = "03B4"),
  list(nazev = "České středohoří",        mn = FALSE, kody = "03B5"),
  list(nazev = "Slavkovský les",          mn = FALSE, kody = "03C1"),
  list(nazev = "Lužické hory",            mn = TRUE,  kody = "04A2"),
  list(nazev = "Ještědsko-kozákovský hřbet", mn = FALSE, kody = "04A3"),
  list(nazev = "Jizerské hory",           mn = TRUE,  kody = "04A6"),
  list(nazev = "Krkonoše",                mn = TRUE,  kody = "04A7"),
  list(nazev = "Orlické hory",            mn = TRUE,  kody = "04B2"),
  list(nazev = "Králický Sněžník",        mn = FALSE, kody = "04C4"),
  list(nazev = "Rychlebské hory",         mn = TRUE,  kody = "04C5"),
  list(nazev = "Hrubý Jeseník",           mn = FALSE, kody = "04C7"),
  list(nazev = "Nízký Jeseník",           mn = FALSE, kody = "04C8"),
  list(nazev = "Brdy",                    mn = TRUE,  kody = c("05A5A", "05A5B")),
  list(nazev = "Pálava",                  mn = FALSE, kody = "09A1"),
  list(nazev = "Ždánický les",            mn = FALSE, kody = "09B1"),
  list(nazev = "Chřiby",                  mn = TRUE,  kody = "09B3"),
  list(nazev = "Bílé Karpaty",            mn = TRUE,  kody = "09C2"),
  list(nazev = "Javorníky",               mn = TRUE,  kody = "09C3"),
  list(nazev = "Hostýnské vrchy",         mn = TRUE,  kody = "09E1A"),
  list(nazev = "Vsetínské vrchy",         mn = TRUE,  kody = "09E1B"),
  list(nazev = "Moravskoslezské Beskydy", mn = TRUE,  kody = "09E3"),
  list(nazev = "Slezské Beskydy",         mn = TRUE,  kody = "09E5")
)
# Žďárské vrchy a Železné hory leží v Českomoravské vrchovině. Když se hledá
# Českomoravská vrchovina, klik na ně se uzná jako správný.
pohori[[1]]$patri_sem <- c("Žďárské vrchy", "Železné hory")

# Každý kód musí v datech existovat právě jednou, jinak skript skončí.
vsechny_kody <- unlist(lapply(pohori, function(p) p$kody))
stopifnot(all(table(factor(jednotky$kod[jednotky$kod %in% vsechny_kody], levels = vsechny_kody)) == 1))

# ---- 3. Obrys ČR a převod do souřadnic SVG ------------------------------------
# Obrys = sjednocení všech celků; plocha má vyjít kolem 78 870 km2.
obrys <- st_union(jednotky[nchar(jednotky$kod) == 4, ])
cat("plocha CR [km2]:", round(as.numeric(st_area(obrys)) / 1e6), "\n")
obrys <- st_simplify(obrys, dTolerance = 200)

ramec   <- st_bbox(obrys)
okraj   <- 12
meritko <- (1000 - 2 * okraj) / (ramec[["xmax"]] - ramec[["xmin"]])
vyska   <- ceiling((ramec[["ymax"]] - ramec[["ymin"]]) * meritko + 2 * okraj)
cat("rozmer mapy: 1000 x", vyska, " | 1 jednotka =", round(1 / meritko), "m\n")

# ---- 4. Cesty pro SVG ---------------------------------------------------------
# Obrys ČR se zpracuje stejným cyklem jako pohoří (poslední položka).
# Sloupec km2 slouží ke kontrole: Šumava asi 1 700, Krkonoše asi 460.
tvary <- c(lapply(pohori, function(p) st_union(jednotky[jednotky$kod %in% p$kody, ])), list(obrys))
cesty <- character(length(tvary))
for (i in seq_along(tvary)) {
  tvar <- st_cast(st_simplify(tvary[[i]], dTolerance = 200), "POLYGON")
  # Drobné odštěpky do 2 km2 (hraniční výběžky) se vynechají.
  tvar <- tvar[as.numeric(st_area(tvar)) > 2e6]
  cesta <- ""
  for (polygon in tvar) {
    for (prstenec in polygon) {
      # Díry do 2 km2 jsou jen spáry mezi nezávisle zjednodušenými jednotkami.
      if (abs(as.numeric(st_area(st_polygon(list(prstenec))))) < 2e6) next
      x <- round((prstenec[, 1] - ramec[["xmin"]]) * meritko + okraj, 1)
      y <- round((ramec[["ymax"]] - prstenec[, 2]) * meritko + okraj, 1)
      n <- length(x) - 1
      cesta <- paste0(cesta, "M", paste(x[1:n], y[1:n], sep = ",", collapse = "L"), "Z")
    }
  }
  cesty[i] <- cesta
  nazev <- if (i <= length(pohori)) pohori[[i]]$nazev else "OBRYS"
  cat(sprintf("%-28s %6.0f km2  casti: %d  znaku: %d\n", nazev,
              sum(as.numeric(st_area(tvar))) / 1e6, length(tvar), nchar(cesta)))
  if (i <= length(pohori)) {
    bod <- st_coordinates(suppressWarnings(st_point_on_surface(tvary[[i]])))
    pohori[[i]]$stitek <- c(round((bod[1] - ramec[["xmin"]]) * meritko + okraj),
                            round((ramec[["ymax"]] - bod[2]) * meritko + okraj))
    pohori[[i]]$cesta <- cesta
    pohori[[i]]$kody <- NULL
    pohori[[i]]$patri_sem <- I(as.character(pohori[[i]]$patri_sem))
  }
}

# ---- 5. Zápis -----------------------------------------------------------------
vystup <- list(sirka = 1000, vyska = vyska, obrys = cesty[length(cesty)], pohori = pohori)
writeLines(c("// Vygenerováno skriptem priprava/01_mapa.R, neupravovat ručně.",
             "// Hranice: ČÚZK, Geomorfologické jednotky ČR, CC BY 4.0, zjednodušeno.",
             paste0("const MAPA = ", toJSON(vystup, auto_unbox = TRUE), ";")),
           here("mapa-data.js"), useBytes = TRUE)
# Kontrola diakritiky: názvy načtené zpět ze souboru musí být stejné jako v seznamu.
zapsano <- sub(";$", "", sub("^const MAPA = ", "", readLines(here("mapa-data.js"), encoding = "UTF-8")[3]))
stopifnot(identical(fromJSON(zapsano)$pohori$nazev, sapply(pohori, function(p) p$nazev)),
          !grepl("<[0-9a-f]{2}>", zapsano))
cat("pohori:", length(pohori), " velikost [kB]:", round(file.size(here("mapa-data.js")) / 1024), "\n")
sessionInfo()
