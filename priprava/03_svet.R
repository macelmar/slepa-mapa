# 03_svet.R
# Vyrobí mapa-svet.js: evropské státy, evropská města a státy USA.
# Spuštění z kořene projektu: Rscript priprava/03_svet.R
#
# Hranice a souřadnice měst: Natural Earth (volné dílo), staženo 2026-12-28 z
#   https://github.com/nvkelso/natural-earth-vector (ne_50m_admin_0_countries,
#   ne_50m_admin_1_states_provinces_lakes, ne_10m_populated_places_simple),
#   v data_raw jsou jen vybrané prvky a sloupce.
# Výběr měst: anglická Wikipedie, stav 2026-12-28, obyvatelé v hranicích města:
#   List of European cities by population within city limits (nad 1 milion),
#   List of cities in the European Union by population within city limits,
#   List of cities and towns in Russia by population, List of cities in Ukraine,
#   List of English districts by population

invisible(Sys.setlocale("LC_CTYPE", "en_US.UTF-8"))   # jinak se rozbije diakritika
stopifnot(l10n_info()[["UTF-8"]])

library(sf)
library(jsonlite)
library(here)
sf_use_s2(FALSE)

staty_ne <- suppressWarnings(st_make_valid(st_read(here("priprava", "data_raw", "ne_staty.geojson"), quiet = TRUE)))
usa_ne   <- suppressWarnings(st_make_valid(st_read(here("priprava", "data_raw", "ne_usa.geojson"), quiet = TRUE)))
mesta_ne <- st_read(here("priprava", "data_raw", "ne_mesta.geojson"), quiet = TRUE)
cat("staty:", nrow(staty_ne), " USA:", nrow(usa_ne), " mesta:", nrow(mesta_ne), "\n")

# ---- 1. Evropské státy: seznam ------------------------------------------------
# 47 států: 43 členů OSN, kteří leží celí nebo zčásti v Evropě, dále Vatikán, Kosovo,
# Kypr a Turecko. Zakavkazsko a Kazachstán se u nás učí jako Asie, proto chybí.
# bod = TRUE: stát je na mapě menší než prst, kreslí se jako tečka.
staty <- read.csv(text = "kod,nazev,bod
ALB,Albánie,F
AND,Andorra,T
BEL,Belgie,F
BLR,Bělorusko,F
BIH,Bosna a Hercegovina,F
BGR,Bulharsko,F
MNE,Černá Hora,F
CZE,Česko,F
DNK,Dánsko,F
EST,Estonsko,F
FIN,Finsko,F
FRA,Francie,F
HRV,Chorvatsko,F
IRL,Irsko,F
ISL,Island,F
ITA,Itálie,F
KOS,Kosovo,F
CYP,Kypr,F
LIE,Lichtenštejnsko,T
LTU,Litva,F
LVA,Lotyšsko,F
LUX,Lucembursko,F
HUN,Maďarsko,F
MLT,Malta,T
MDA,Moldavsko,F
MCO,Monako,T
DEU,Německo,F
NLD,Nizozemsko,F
NOR,Norsko,F
POL,Polsko,F
PRT,Portugalsko,F
AUT,Rakousko,F
ROU,Rumunsko,F
RUS,Rusko,F
GRC,Řecko,F
SMR,San Marino,T
MKD,Severní Makedonie,F
SVK,Slovensko,F
SVN,Slovinsko,F
GBR,Spojené království,F
SRB,Srbsko,F
ESP,Španělsko,F
SWE,Švédsko,F
CHE,Švýcarsko,F
TUR,Turecko,F
UKR,Ukrajina,F
VAT,Vatikán,T", colClasses = c("character", "character", "logical"), encoding = "UTF-8")
stopifnot(nrow(staty) == 47, !anyDuplicated(staty$kod), all(staty$kod %in% staty_ne$ADM0_A3))

# ---- 2. Evropská města: seznam ------------------------------------------------
# Všechna města nad 700 tisíc obyvatel a největší město každého dalšího státu
# (kromě států kreslených tečkou). Belgie: Brusel, počítaný jako celý region.
# ne = název v Natural Earth, mn = TRUE: množné číslo (Atény jsou).
mesta <- read.csv(text = "nazev,ne,kod,mn
Istanbul,Istanbul,TUR,F
Moskva,Moscow,RUS,F
Londýn,London,GBR,F
Petrohrad,St.  Petersburg,RUS,F
Berlín,Berlin,DEU,F
Madrid,Madrid,ESP,F
Kyjev,Kyiv,UKR,F
Řím,Rome,ITA,F
Paříž,Paris,FRA,F
Vídeň,Vienna,AUT,F
Minsk,Minsk,BLR,F
Hamburk,Hamburg,DEU,F
Varšava,Warsaw,POL,F
Barcelona,Barcelona,ESP,F
Bukurešť,Bucharest,ROU,F
Bělehrad,Belgrade,SRB,F
Budapešť,Budapest,HUN,F
Mnichov,Munich,DEU,F
Charkov,Kharkiv,UKR,F
Praha,Prague,CZE,F
Milán,Milan,ITA,F
Kazaň,Kazan,RUS,F
Sofie,Sofia,BGR,F
Nižnij Novgorod,Nizhny Novgorod,RUS,F
Ufa,Ufa,RUS,F
Birmingham,Birmingham,GBR,F
Krasnodar,Krasnodar,RUS,F
Samara,Samara,RUS,F
Rostov na Donu,Rostov,RUS,F
Voroněž,Voronezh,RUS,F
Perm,Perm,RUS,F
Kolín nad Rýnem,Cologne,DEU,F
Volgograd,Volgograd,RUS,F
Oděsa,Odessa,UKR,F
Stockholm,Stockholm,SWE,F
Dnipro,Dnipro,UKR,F
Amsterdam,Amsterdam,NLD,F
Neapol,Naples,ITA,F
Doněck,Donetsk,UKR,F
Saratov,Saratov,RUS,F
Marseille,Marseille,FRA,F
Turín,Turin,ITA,F
Valencie,Valencia,ESP,F
Leeds,Leeds,GBR,F
Krakov,Kraków,POL,F
Záhřeb,Zagreb,HRV,F
Frankfurt nad Mohanem,Frankfurt,DEU,F
Oslo,Oslo,NOR,F
Lvov,Lviv,UKR,F
Záporoží,Zaporizhzhya,UKR,F
Zaragoza,Zaragoza,ESP,F
Sevilla,Seville,ESP,F
Brusel,Brussels,BEL,F
Helsinky,Helsinki,FIN,T
Kodaň,København,DNK,F
Lisabon,Lisbon,PRT,F
Atény,Athens,GRC,T
Vilnius,Vilnius,LTU,F
Dublin,Dublin,IRL,F
Riga,Riga,LVA,F
Kišiněv,Chișinău,MDA,F
Bratislava,Bratislava,SVK,F
Curych,Zürich,CHE,F
Tallinn,Tallinn,EST,F
Skopje,Skopje,MKD,F
Tirana,Tirana,ALB,F
Lublaň,Ljubljana,SVN,F
Sarajevo,Sarajevo,BIH,F
Priština,Pristina,KOS,F
Podgorica,Podgorica,MNE,F
Reykjavík,Reykjavík,ISL,F
Nikósie,Nicosia,CYP,F
Lucemburk,Luxembourg,LUX,F", colClasses = c(rep("character", 3), "logical"), encoding = "UTF-8", strip.white = FALSE)
stopifnot(!anyDuplicated(mesta$nazev))
# Kde Natural Earth město nenajde, vypíše se a skript skončí.
nalezeno <- match(paste(mesta$ne, mesta$kod), paste(mesta_ne$name, mesta_ne$adm0_a3))
if (anyNA(nalezeno)) stop("nenalezeno: ", paste(mesta$ne[is.na(nalezeno)], collapse = ", "))
# Každý stát kromě teček má mít aspoň jedno město.
cat("staty bez mesta (jen tecky):", setdiff(staty$kod[!staty$bod], mesta$kod), "\n")

# ---- 3. Úpravy hranic ---------------------------------------------------------
# Natural Earth kreslí Krym k Rusku. Podle mezinárodního práva patří Ukrajině, proto
# se ruský polygon, ve kterém leží Simferopol, přesune k Ukrajině.
geo <- st_geometry(staty_ne)
names(geo) <- staty_ne$ADM0_A3
rusko <- st_cast(geo["RUS"], "POLYGON")
krym  <- lengths(suppressMessages(st_intersects(rusko, st_sfc(st_point(c(34.1, 44.95)), crs = 4326)))) > 0
cat("polygonu Krymu presunuto k Ukrajine:", sum(krym), "(ma byt 1)\n")
stopifnot(sum(krym) == 1)
geo["RUS"] <- st_union(rusko[!krym])
geo["UKR"] <- suppressMessages(st_union(geo["UKR"], rusko[krym]))
# Severní Kypr ke Kypru, Alandy k Finsku. Malé nafouknutí zacelí spáru na Kypru.
geo["CYP"] <- suppressWarnings(suppressMessages(st_buffer(st_buffer(st_union(geo["CYP"], geo["CYN"]), 0.03), -0.03)))
geo["FIN"] <- suppressMessages(st_union(geo["FIN"], geo["ALD"]))
pozadi_kody <- setdiff(staty_ne$ADM0_A3, c(staty$kod, "CYN", "ALD"))

# ---- 4. Evropa: projekce a výřez ----------------------------------------------
# EPSG:3035 (Lambert, zachovává plochy). Výřez od Islandu po Ural a od Malty po
# Nordkapp; zámořská území, Špicberky a asijské Rusko zůstanou mimo.
hrube  <- st_as_sfc(st_bbox(c(xmin = -28, ymin = 30, xmax = 72, ymax = 76), crs = 4326))
evropa <- suppressWarnings(suppressMessages(st_transform(st_intersection(geo, hrube), 3035)))
names(evropa) <- names(geo)[lengths(suppressMessages(st_intersects(geo, hrube))) > 0]
body   <- st_transform(st_geometry(mesta_ne)[nalezeno], 3035)

# Západní okraj podle Islandu a Lisabonu (Portugalsko jako celek má i Azory a Madeiru).
vyrez <- c(xmin = min(st_bbox(evropa["ISL"])[["xmin"]], st_coordinates(body)[, 1]) - 90000,
           ymin = st_bbox(evropa[c("CYP", "MLT", "GRC")])[["ymin"]] - 60000,   # nejjižnější na mapě
           xmax = max(st_coordinates(body)[, 1] + 160000, st_bbox(evropa["TUR"])[["xmax"]] + 30000),
           ymax = st_bbox(suppressWarnings(st_crop(evropa["NOR"], c(xmin = 4e6, ymin = 3e6, xmax = 5.4e6, ymax = 5.45e6))))[["ymax"]] + 40000)
vyrez_plocha <- st_as_sfc(st_bbox(vyrez, crs = st_crs(3035)))
evropa_jmena <- names(evropa)
evropa <- lapply(evropa_jmena, function(k) suppressWarnings(suppressMessages(st_intersection(st_make_valid(evropa[k]), vyrez_plocha))))
names(evropa) <- evropa_jmena
meritko_e <- 1000 / (vyrez[["xmax"]] - vyrez[["xmin"]])
vyska_e   <- round((vyrez[["ymax"]] - vyrez[["ymin"]]) * meritko_e)
cat("Evropa: 1000 x", vyska_e, " | 1 jednotka =", round(1 / meritko_e), "m\n")

# ---- 5. USA: tři projekce složené do jedné mapy ---------------------------------
# Hlavní část EPSG:5070. Aljaška EPSG:3338 zmenšená na 35 %, Havaj ve skutečné
# velikosti; obě vlevo dole pod hlavní částí, jak je v atlasech zvykem.
usa_cz <- c(California = "Kalifornie", "New Mexico" = "Nové Mexiko", "North Carolina" = "Severní Karolína",
            "South Carolina" = "Jižní Karolína", "North Dakota" = "Severní Dakota", "South Dakota" = "Jižní Dakota",
            Virginia = "Virginie", "West Virginia" = "Západní Virginie", Pennsylvania = "Pensylvánie",
            Georgia = "Georgie", Hawaii = "Havaj", Alaska = "Aljaška")
usa_ne <- usa_ne[usa_ne$postal != "DC", ]                 # District of Columbia není stát
stopifnot(nrow(usa_ne) == 50, all(names(usa_cz) %in% usa_ne$name))
usa <- vector("list", 50)
hlavni <- st_transform(st_geometry(usa_ne)[!usa_ne$postal %in% c("AK", "HI")], 5070)
ram <- st_bbox(hlavni)
usa[!usa_ne$postal %in% c("AK", "HI")] <- lapply(seq_along(hlavni), function(i) st_sfc(hlavni[[i]]))
aljaska <- st_sfc(st_transform(st_geometry(usa_ne)[usa_ne$postal == "AK"], 3338)[[1]] * 0.35)
havaj   <- st_transform(st_geometry(usa_ne)[usa_ne$postal == "HI"],
                        "+proj=aea +lat_1=8 +lat_2=18 +lat_0=13 +lon_0=-157 +datum=NAD83 +units=m")
havaj   <- st_sfc(havaj[[1]])
usa[[which(usa_ne$postal == "AK")]] <- aljaska + c(ram[["xmin"]] - st_bbox(aljaska)[["xmin"]] - 50000, ram[["ymin"]] - st_bbox(aljaska)[["ymin"]] - 80000)
usa[[which(usa_ne$postal == "HI")]] <- havaj + c(-1000000 - st_bbox(havaj)[["xmin"]], ram[["ymin"]] - st_bbox(havaj)[["ymin"]] - 80000)
ram <- c(xmin = ram[["xmin"]] - 70000, ymin = ram[["ymin"]] - 100000, xmax = ram[["xmax"]] + 30000, ymax = ram[["ymax"]] + 30000)
meritko_u <- 1000 / (ram[["xmax"]] - ram[["xmin"]])
vyska_u   <- round((ram[["ymax"]] - ram[["ymin"]]) * meritko_u)
cat("USA: 1000 x", vyska_u, " | 1 jednotka =", round(1 / meritko_u), "m\n")

# ---- 6. Cesty pro SVG -----------------------------------------------------------
# Tři skupiny ploch jedním cyklem: státy Evropy, okolní země na pozadí, státy USA.
# Ostrůvky pod 1 jednotku čtvereční se vynechají, pokud nejde o jediný kus státu.
plochy <- c(evropa[staty$kod], evropa[intersect(pozadi_kody, names(evropa))], usa)
druh   <- c(rep("stat", 47), rep("pozadi", length(intersect(pozadi_kody, names(evropa)))), rep("usa", 50))
cesty  <- character(length(plochy))
stitky <- vector("list", length(plochy))
for (i in seq_along(plochy)) {
  if (druh[i] == "usa") { r <- ram; m <- meritko_u } else { r <- vyrez; m <- meritko_e }
  g <- plochy[[i]]
  if (length(g) == 0 || all(st_is_empty(g))) next
  kusy <- suppressWarnings(st_cast(st_collection_extract(g, "POLYGON"), "POLYGON"))
  plocha_kusu <- as.numeric(st_area(kusy)) * m^2
  kusy <- kusy[plocha_kusu > 1 | plocha_kusu == max(plocha_kusu)]
  cesta <- ""
  for (kus in kusy) for (prstenec in kus) {
    x <- round((prstenec[, 1] - r[["xmin"]]) * m, 1)
    y <- round((r[["ymax"]] - prstenec[, 2]) * m, 1)
    ponechat <- c(TRUE, diff(x) != 0 | diff(y) != 0)     # bez bodů, které zaokrouhlením splynuly
    x <- x[ponechat]; y <- y[ponechat]; n <- length(x) - 1
    if (n < 3) next
    cesta <- paste0(cesta, "M", paste(x[1:n], y[1:n], sep = ",", collapse = "L"), "Z")
  }
  cesty[i] <- cesta
  bod <- st_coordinates(suppressWarnings(st_point_on_surface(kusy[which.max(as.numeric(st_area(kusy)))])))
  stitky[[i]] <- c(round((bod[1] - r[["xmin"]]) * m, 1), round((r[["ymax"]] - bod[2]) * m, 1))
}

polozky_statu <- lapply(1:47, function(i) {
  s <- stitky[[i]]
  if (staty$bod[i]) list(nazev = staty$nazev[i], mn = FALSE, bod = TRUE, stitek = s, cesta = sprintf("M%s,%sL%s,%s", s[1], s[2], s[1], s[2]))
  else list(nazev = staty$nazev[i], mn = FALSE, stitek = s, cesta = cesty[i])
})
xy <- st_coordinates(body)
polozky_mest <- lapply(seq_len(nrow(mesta)), function(i) {
  s <- c(round((xy[i, 1] - vyrez[["xmin"]]) * meritko_e, 1), round((vyrez[["ymax"]] - xy[i, 2]) * meritko_e, 1))
  list(nazev = mesta$nazev[i], mn = mesta$mn[i], bod = TRUE, stitek = s, cesta = sprintf("M%s,%sL%s,%s", s[1], s[2], s[1], s[2]))
})
nazvy_usa <- ifelse(usa_ne$name %in% names(usa_cz), usa_cz[usa_ne$name], usa_ne$name)
polozky_usa <- lapply(1:50, function(i) list(nazev = nazvy_usa[i], mn = FALSE, stitek = stitky[[which(druh == "usa")[i]]], cesta = cesty[which(druh == "usa")[i]]))
# Vatikán a Monako po zaokrouhlení zmizí, kreslí se ale tečkou.
prazdne <- nchar(cesty) <= 10 & druh != "pozadi" & !c(staty$bod, rep(FALSE, length(plochy) - 47))
stopifnot(!any(prazdne), lengths(stitky[druh != "pozadi"]) == 2,
          all(lengths(suppressMessages(st_intersects(body, vyrez_plocha))) == 1))   # nikdo nevypadl z výřezu

# ---- 7. Zápis -------------------------------------------------------------------
svet <- list(evropa = list(sirka = 1000, vyska = vyska_e, pozadi = paste(cesty[druh == "pozadi"], collapse = ""),
                           staty = polozky_statu, mesta = polozky_mest),
             usa = list(sirka = 1000, vyska = vyska_u, staty = polozky_usa))
writeLines(c("// Vygenerováno skriptem priprava/03_svet.R, neupravovat ručně.",
             "// Hranice a města: Natural Earth, volné dílo.",
             paste0("const SVET = ", toJSON(svet, auto_unbox = TRUE), ";")),
           here("mapa-svet.js"), useBytes = TRUE)
zapsano <- sub(";$", "", sub("^const SVET = ", "", readLines(here("mapa-svet.js"), encoding = "UTF-8")[3]))
stopifnot(identical(fromJSON(zapsano)$evropa$staty$nazev, staty$nazev), !grepl("<[0-9a-f]{2}>", zapsano))
cat("staty:", length(polozky_statu), " mesta:", length(polozky_mest), " USA:", length(polozky_usa),
    " velikost [kB]:", round(file.size(here("mapa-svet.js")) / 1024), "\n")
sessionInfo()
