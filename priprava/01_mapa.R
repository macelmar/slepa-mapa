# 01_mapa.R
# Z dat ČÚZK vyrobí mapa-data.js pro aplikaci: obrys ČR, pohoří, řeky,
# kraje, největší města, nejvyšší hory, přehrady a nížiny.
# Spuštění z kořene projektu: Rscript priprava/01_mapa.R
#
# Zdroj hranic a toků: ČÚZK, licence CC BY 4.0, staženo 2026-12-28, EPSG:32633,
# zjednodušeno serverem na 60 m (maxAllowableOffset=60)
#   celky, podcelky: https://ags.cuzk.gov.cz/arcgis/rest/services/GeomorfologickeJednotky/MapServer
#                    vrstvy 39 a 35
#   reky_osy:        https://ags.cuzk.gov.cz/arcgis/rest/services/DATA250/MapServer
#                    vrstva 102 (osy toků, souvislé i přes přehrady), výběr podle NAMN1
#   kraje:           https://ags.cuzk.gov.cz/arcgis/rest/services/RUIAN/MapServer
#                    vrstva 17 (vyšší územní samosprávné celky a Praha)
#   ceska_mesta:     DATA250 jako řeky, vrstvy 7-10 (názvy měst), výběr podle NAMN1
#   ceske_hory:      DATA250, vrstva 18 (kótované body), výběr podle jména a výšky ZV2
#   nadrze:          DATA250, vrstva 108 (vodní plochy), výběr podle NAMN1
#
# Výběr učiva (pohoří, hory, řeky, přehrady a nížiny): materiály Metodického portálu RVP (NPI, organizace MŠMT)
#   B, C a D portál řadí do 1. stupně, 2. období (4. a 5. třída), ověřeno 2026-12-28.
#   A  hodina vlastivědy pro 4. ročník, mojeedu.npi.cz, kód portal-237
#   B  pracovní list Řeky a jejich přítoky, kód dum-d827, úkol 1
#   C  pracovní list Vodstvo ČR, kód dum-d356
#   D  pracovní list Pohoří, hory a nížiny ČR, kód dum-d826, úkol 1
#   pohoří = všech 13 z D (obsahuje i všech 6 z A)
#   hory a nížiny = všech 13 hor a 4 nížiny z D; přehrady = všech 8 z B, úkol 3
#   řeky   = všech 8 z A a k nim řeky, které jsou zároveň v B i C (7 dalších)

# Bez UTF-8 by R zapsal "Hrub<c3><bd> Jeseník". Rscript se tu spouští v locale "C",
# proto se nastaví hned na začátku, ještě před texty s diakritikou.
invisible(Sys.setlocale("LC_CTYPE", "en_US.UTF-8"))
stopifnot(l10n_info()[["UTF-8"]])

library(sf)
library(jsonlite)
library(here)

# ---- 1. Načtení ---------------------------------------------------------------
# Čekáme 94 celků, 254 podcelků a 1441 úseků řek.
celky      <- st_read(here("priprava", "data_raw", "celky.geojson"), quiet = TRUE)
podcelky_1 <- st_read(here("priprava", "data_raw", "podcelky_1.geojson"), quiet = TRUE)
podcelky_2 <- st_read(here("priprava", "data_raw", "podcelky_2.geojson"), quiet = TRUE)
osy_rek    <- st_read(here("priprava", "data_raw", "reky_osy.geojson"), quiet = TRUE)
kraje_cuzk <- st_read(here("priprava", "data_raw", "kraje.geojson"), quiet = TRUE)
mesta_cuzk <- st_read(here("priprava", "data_raw", "ceska_mesta.geojson"), quiet = TRUE)
hory_cuzk <- st_read(here("priprava", "data_raw", "ceske_hory.geojson"), quiet = TRUE)
nadrze_cuzk <- st_read(here("priprava", "data_raw", "nadrze.geojson"), quiet = TRUE)
stopifnot(nrow(hory_cuzk) == 13, nrow(nadrze_cuzk) == 10)   # Nové Mlýny mají tři nádrže
stopifnot(nrow(kraje_cuzk) == 14, nrow(mesta_cuzk) == 30)
cat("celky:", nrow(celky), " podcelky:", nrow(podcelky_1) + nrow(podcelky_2),
    " useky rek:", nrow(osy_rek), "\n")

jednotky <- rbind(
  st_sf(kod = celky$CELEK_K,         geometry = st_geometry(celky)),
  st_sf(kod = podcelky_1$PODCELEK_K, geometry = st_geometry(podcelky_1)),
  st_sf(kod = podcelky_2$PODCELEK_K, geometry = st_geometry(podcelky_2))
)
# Souřadnice jsou v UTM 33N, GeoJSON to ale neuvádí a sf předpokládá WGS 84.
jednotky <- st_make_valid(suppressWarnings(st_set_crs(jednotky, 32633)))
osy_rek  <- suppressWarnings(st_set_crs(osy_rek, 32633))
kraje_cuzk <- st_make_valid(suppressWarnings(st_set_crs(kraje_cuzk, 32633)))
mesta_cuzk <- suppressWarnings(st_set_crs(mesta_cuzk, 32633))
hory_cuzk <- suppressWarnings(st_set_crs(hory_cuzk, 32633))
nadrze_cuzk <- st_make_valid(suppressWarnings(st_set_crs(nadrze_cuzk, 32633)))

# ---- 2. Seznam pohoří a řek ---------------------------------------------------
# mn = množné číslo (Krkonoše jsou / Šumava je)
# zdroj = z jakých jednotek nebo toků se položka skládá
pohori <- list(
  list(nazev = "Českomoravská vrchovina", mn = FALSE, zdroj = c("02C1", "02C2", "02C3", "02C4", "02C5", "02C6", "02C7")),
  list(nazev = "Český les",               mn = FALSE, zdroj = "01A1"),
  list(nazev = "Šumava",                  mn = FALSE, zdroj = "01B1"),
  list(nazev = "Krušné hory",             mn = TRUE,  zdroj = "03A2"),
  list(nazev = "České středohoří",        mn = FALSE, zdroj = "03B5"),
  list(nazev = "Lužické hory",            mn = TRUE,  zdroj = "04A2"),
  list(nazev = "Jizerské hory",           mn = TRUE,  zdroj = "04A6"),
  list(nazev = "Krkonoše",                mn = TRUE,  zdroj = "04A7"),
  list(nazev = "Orlické hory",            mn = TRUE,  zdroj = "04B2"),
  list(nazev = "Hrubý Jeseník",           mn = FALSE, zdroj = "04C7"),
  list(nazev = "Brdy",                    mn = TRUE,  zdroj = c("05A5A", "05A5B")),
  list(nazev = "Bílé Karpaty",            mn = TRUE,  zdroj = "09C2"),
  list(nazev = "Moravskoslezské Beskydy", mn = TRUE,  zdroj = "09E3")
)
# Polabská nížina nemá přesnou hranici. Tady je to Středolabská, Východolabská
# a Dolnooharská tabule, tedy rovina kolem Labe zhruba od Jaroměře po Lovosice.
niziny <- list(
  list(nazev = "Polabská nížina",        mn = FALSE, zdroj = c("06B3", "06C1", "06B1")),
  list(nazev = "Dyjsko-svratecký úval",  mn = FALSE, zdroj = "08A1"),
  list(nazev = "Hornomoravský úval",     mn = FALSE, zdroj = "08A3"),
  list(nazev = "Dolnomoravský úval",     mn = FALSE, zdroj = "10A1")
)
# Vltava je i s Teplou Vltavou a Dyje s Moravskou Dyjí, aby řeky začínaly tam,
# kde se učí jejich pramen (Šumava, Českomoravská vrchovina).
reky <- list(
  list(nazev = "Labe",     mn = FALSE, zdroj = "Labe"),
  list(nazev = "Vltava",   mn = FALSE, zdroj = c("Vltava", "Teplá Vltava")),
  list(nazev = "Morava",   mn = FALSE, zdroj = "Morava"),
  list(nazev = "Odra",     mn = FALSE, zdroj = "Odra"),
  list(nazev = "Ohře",     mn = FALSE, zdroj = "Ohře"),
  list(nazev = "Berounka", mn = FALSE, zdroj = "Berounka"),
  list(nazev = "Sázava",   mn = FALSE, zdroj = "Sázava"),
  list(nazev = "Dyje",     mn = FALSE, zdroj = c("Dyje", "Moravská Dyje")),
  list(nazev = "Jizera",   mn = FALSE, zdroj = "Jizera"),
  list(nazev = "Otava",    mn = FALSE, zdroj = "Otava"),
  list(nazev = "Lužnice",  mn = FALSE, zdroj = "Lužnice"),
  list(nazev = "Svratka",  mn = FALSE, zdroj = "Svratka"),
  list(nazev = "Svitava",  mn = FALSE, zdroj = "Svitava"),
  list(nazev = "Jihlava",  mn = FALSE, zdroj = "Jihlava"),
  list(nazev = "Opava",    mn = FALSE, zdroj = "Opava")
)
kraje <- lapply(kraje_cuzk$nazev, function(k) list(nazev = k, mn = FALSE))
# Každý kód musí v datech existovat právě jednou a každá řeka aspoň jednou.
kody <- unlist(lapply(c(pohori, niziny), function(p) p$zdroj))
toky <- unlist(lapply(reky, function(r) r$zdroj))
stopifnot(all(table(factor(jednotky$kod[jednotky$kod %in% kody], levels = kody)) == 1),
          all(toky %in% osy_rek$NAMN1))

# ---- 3. Obrys ČR a měřítko ----------------------------------------------------
# Obrys = sjednocení všech celků; plocha má vyjít kolem 78 870 km2.
obrys <- st_union(jednotky[nchar(jednotky$kod) == 4, ])
cat("plocha CR [km2]:", round(as.numeric(st_area(obrys)) / 1e6), "\n")
obrys <- st_simplify(obrys, dTolerance = 200)

ramec   <- st_bbox(obrys)
okraj   <- 12
meritko <- (1000 - 2 * okraj) / (ramec[["xmax"]] - ramec[["xmin"]])
vyska   <- ceiling((ramec[["ymax"]] - ramec[["ymin"]]) * meritko + 2 * okraj)
cat("rozmer mapy: 1000 x", vyska, " | 1 jednotka =", round(1 / meritko), "m\n")

# ---- 4. Plochy: pohoří, nížiny a obrys ------------------------------------------------
# km2 slouží ke kontrole: Šumava asi 1 700, Krkonoše asi 460.
plochy <- c(pohori, niziny)
tvary <- c(lapply(plochy, function(p) st_union(jednotky[jednotky$kod %in% p$zdroj, ])), list(obrys))
cesty <- character(length(tvary))
for (i in seq_along(tvary)) {
  tvar <- st_cast(st_simplify(tvary[[i]], dTolerance = 200), "POLYGON")
  tvar <- tvar[as.numeric(st_area(tvar)) > 2e6]          # bez odštěpků do 2 km2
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
  if (i > length(plochy)) break
  cat(sprintf("%-26s %6.0f km2  casti: %d\n", plochy[[i]]$nazev, sum(as.numeric(st_area(tvar))) / 1e6, length(tvar)))
  bod <- st_coordinates(st_point_on_surface(tvary[[i]]))
  plochy[[i]]$stitek <- c(round((bod[1] - ramec[["xmin"]]) * meritko + okraj),
                          round((ramec[["ymax"]] - bod[2]) * meritko + okraj))
  plochy[[i]]$cesta <- cesta
  plochy[[i]]$zdroj <- NULL
}
pohori <- plochy[seq_along(pohori)]
niziny <- plochy[-seq_along(pohori)]

# ---- 5. Čáry: řeky ------------------------------------------------------------
# km slouží ke kontrole: Vltava asi 430, Labe v ČR asi 370, Morava asi 270.
for (i in seq_along(reky)) {
  osa   <- st_union(osy_rek[osy_rek$NAMN1 %in% reky[[i]]$zdroj, ])
  # Úseky se spojí do co nejdelších čar, jinak by zjednodušení nic nezjednodušilo.
  useky <- st_cast(st_line_merge(osa), "LINESTRING")
  # Krátký úsek (do 6 km) dál než 5 km od zbytku řeky je jmenovec nebo odtržený kousek
  # u hranic. U Lužnice se mají vyřadit dva: potok Lužnice a horní tok u Pohoří na Šumavě.
  kratke <- as.numeric(st_length(useky)) < 6000
  mimo   <- kratke & as.numeric(st_distance(useky, st_union(useky[!kratke]))) > 5000
  if (any(mimo)) cat("  vyrazeno:", reky[[i]]$nazev, round(as.numeric(st_length(useky[mimo])) / 1000, 1), "km\n")
  useky <- useky[!mimo]
  delka <- sum(as.numeric(st_length(useky))) / 1000
  useky <- st_simplify(useky, dTolerance = 200)
  useky <- useky[as.numeric(st_length(useky)) > 500]     # bez krátkých ramen
  cesta <- ""
  for (usek in useky) {
    x <- round((usek[, 1] - ramec[["xmin"]]) * meritko + okraj, 1)
    y <- round((ramec[["ymax"]] - usek[, 2]) * meritko + okraj, 1)
    cesta <- paste0(cesta, "M", paste(x, y, sep = ",", collapse = "L"))
  }
  cat(sprintf("%-10s %4.0f km  useku: %d  znaku: %d\n", reky[[i]]$nazev, delka, length(useky), nchar(cesta)))
  # Popisek patří doprostřed nejdelšího úseku.
  nejdelsi <- useky[which.max(as.numeric(st_length(useky)))]
  bod <- st_coordinates(st_line_sample(nejdelsi, sample = 0.5))
  reky[[i]]$stitek <- c(round((bod[1] - ramec[["xmin"]]) * meritko + okraj),
                        round((ramec[["ymax"]] - bod[2]) * meritko + okraj))
  reky[[i]]$cesta <- cesta
  reky[[i]]$zdroj <- NULL
}

# ---- 6. Kraje -----------------------------------------------------------------
# Součet ploch má vyjít kolem 78 870 km2. Středočeský kraj má díru, ve které je Praha.
for (i in seq_along(kraje)) {
  tvar  <- st_cast(st_simplify(st_geometry(kraje_cuzk)[i], dTolerance = 200), "POLYGON")
  tvar  <- tvar[as.numeric(st_area(tvar)) > 2e6]
  cesta <- ""
  for (polygon in tvar) {
    for (prstenec in polygon) {
      if (abs(as.numeric(st_area(st_polygon(list(prstenec))))) < 2e6) next
      x <- round((prstenec[, 1] - ramec[["xmin"]]) * meritko + okraj, 1)
      y <- round((ramec[["ymax"]] - prstenec[, 2]) * meritko + okraj, 1)
      n <- length(x) - 1
      cesta <- paste0(cesta, "M", paste(x[1:n], y[1:n], sep = ",", collapse = "L"), "Z")
    }
  }
  bod <- st_coordinates(st_point_on_surface(st_geometry(kraje_cuzk)[i]))
  kraje[[i]]$stitek <- c(round((bod[1] - ramec[["xmin"]]) * meritko + okraj),
                         round((ramec[["ymax"]] - bod[2]) * meritko + okraj))
  kraje[[i]]$cesta <- cesta
}
cat("kraje:", length(kraje), " plocha celkem [km2]:", round(sum(as.numeric(st_area(kraje_cuzk))) / 1e6), "\n")

# ---- 7. Největší města --------------------------------------------------------
# 30 největších měst podle ČSÚ (Demografická ročenka měst, stav k 31. 12. 2025).
# Poslední je Znojmo (33 989), pod čarou zůstal Třinec (33 523). Sloupec PPL v datech
# ČÚZK je starší, pořadí se podle něj neurčuje.
stopifnot(all(lengths(st_intersects(mesta_cuzk, kraje_cuzk)) == 1))   # každé leží v Česku
xy <- st_coordinates(mesta_cuzk)
mesta <- lapply(seq_len(nrow(mesta_cuzk)), function(i) {
  s <- c(round((xy[i, 1] - ramec[["xmin"]]) * meritko + okraj, 1),
         round((ramec[["ymax"]] - xy[i, 2]) * meritko + okraj, 1))
  list(nazev = mesta_cuzk$NAMN1[i],
       mn = mesta_cuzk$NAMN1[i] %in% c("České Budějovice", "Karlovy Vary", "Pardubice", "Teplice"),
       bod = TRUE, stitek = s, cesta = sprintf("M%s,%sL%s,%s", s[1], s[2], s[1], s[2]))
})

# ---- 8. Nejvyšší hory, přehrady a nížiny ---------------------------------------
# Ke každé hoře výška a pohoří; po správné odpovědi se ukážou. Hora má ležet v pohoří,
# ke kterému se píše, výpis ukazuje vzdálenost v km (má být 0 nebo blízko nuly).
hory_v <- c("Klínovec" = "Krušné hory", "Velká Javořina" = "Bílé Karpaty", "Sněžka" = "Krkonoše",
            "Lysá hora" = "Moravskoslezské Beskydy", "Praděd" = "Hrubý Jeseník", "Čerchov" = "Český les",
            "Plechý" = "Šumava", "Javořice" = "Českomoravská vrchovina", "Milešovka" = "České středohoří",
            "Luž" = "Lužické hory", "Tok" = "Brdy", "Smrk" = "Jizerské hory", "Velká Deštná" = "Orlické hory")
nazvy_pohori <- sapply(pohori, function(p) p$nazev)
stopifnot(setequal(hory_v, nazvy_pohori), setequal(names(hory_v), hory_cuzk$NAMN1))
xy <- st_coordinates(hory_cuzk)
hory <- lapply(seq_len(nrow(hory_cuzk)), function(i) {
  kde <- hory_v[[hory_cuzk$NAMN1[i]]]
  cat(sprintf("%-15s %5d m  %-26s %.1f km\n", hory_cuzk$NAMN1[i], hory_cuzk$ZV2[i], kde,
              as.numeric(st_distance(hory_cuzk[i, ], tvary[[match(kde, nazvy_pohori)]])) / 1000))
  s <- c(round((xy[i, 1] - ramec[["xmin"]]) * meritko + okraj, 1), round((ramec[["ymax"]] - xy[i, 2]) * meritko + okraj, 1))
  list(nazev = hory_cuzk$NAMN1[i], mn = FALSE, bod = TRUE,
       dodatek = paste0(format(hory_cuzk$ZV2[i], big.mark = "\u00a0"), " m, ", kde),
       stitek = s, cesta = sprintf("M%s,%sL%s,%s", s[1], s[2], s[1], s[2]))
})

nadrze_v <- list(Lipno = c("Lipno I", "Vltava", F), Orlík = c("Orlík", "Vltava", F), Slapy = c("Slapy", "Vltava", T),
                 Švihov = c("Švihov", "Želivka", F), Nechranice = c("Nechranice", "Ohře", T), Dalešice = c("Dalešice", "Jihlava", T),
                 Vranov = c("Vranov", "Dyje", F), "Nové Mlýny" = c("Nové Mlýny", "Dyje", T))
nadrze <- lapply(names(nadrze_v), function(jmeno) {
  tvar <- st_union(nadrze_cuzk[startsWith(nadrze_cuzk$NAMN1, paste("vodní nádrž", nadrze_v[[jmeno]][1])), ])
  xy <- st_coordinates(suppressWarnings(st_point_on_surface(tvar)))
  s <- c(round((xy[1] - ramec[["xmin"]]) * meritko + okraj, 1), round((ramec[["ymax"]] - xy[2]) * meritko + okraj, 1))
  list(nazev = jmeno, mn = as.logical(nadrze_v[[jmeno]][3]), bod = TRUE, druh = "nadrz", ukol = "Najdi přehradu:",
       dodatek = paste("Řeka", nadrze_v[[jmeno]][2]), stitek = s, cesta = sprintf("M%s,%sL%s,%s", s[1], s[2], s[1], s[2]))
})
niziny <- lapply(niziny, function(p) c(p, list(druh = "nizina", ukol = "Najdi nížinu:")))

# ---- 9. Zápis -----------------------------------------------------------------
vystup <- list(sirka = 1000, vyska = vyska, obrys = cesty[length(cesty)], pohori = pohori, reky = reky, kraje = kraje, mesta = mesta,
               hory = hory, vody = c(niziny, nadrze))
writeLines(c("// Vygenerováno skriptem priprava/01_mapa.R, neupravovat ručně.",
             "// Hranice pohoří a krajů, toky řek: ČÚZK, CC BY 4.0, zjednodušeno.",
             paste0("const MAPA = ", toJSON(vystup, auto_unbox = TRUE), ";")),
           here("mapa-data.js"), useBytes = TRUE)

# Kontrola diakritiky: názvy načtené zpět ze souboru musí být stejné jako v seznamu.
zapsano <- sub(";$", "", sub("^const MAPA = ", "", readLines(here("mapa-data.js"), encoding = "UTF-8")[3]))
stopifnot(identical(fromJSON(zapsano)$pohori$nazev, sapply(pohori, function(p) p$nazev)),
          identical(fromJSON(zapsano)$kraje$nazev, kraje_cuzk$nazev),
          identical(fromJSON(zapsano)$mesta$nazev, mesta_cuzk$NAMN1),
          identical(fromJSON(zapsano)$reky$nazev, sapply(reky, function(r) r$nazev)),
          !grepl("<[0-9a-f]{2}>", zapsano))
cat("hory:", length(hory), " prehrady a niziny:", length(niziny) + length(nadrze), "\n")
cat("pohori:", length(pohori), " reky:", length(reky),
    " velikost [kB]:", round(file.size(here("mapa-data.js")) / 1024), "\n")
sessionInfo()
