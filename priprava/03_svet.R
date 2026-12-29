# 03_svet.R
# Vyrobí mapa-svet.js: státy, hlavní města, města, pohoří a řeky Evropy a státy USA.
# Spuštění z kořene projektu: Rscript priprava/03_svet.R
#
# Hranice a souřadnice měst: Natural Earth (volné dílo), staženo 2026-12-28 z
#   https://github.com/nvkelso/natural-earth-vector (ne_50m_admin_0_countries,
#   ne_50m_admin_1_states_provinces_lakes, ne_10m_populated_places_simple,
#   ne_10m_geography_regions_polys, ne_10m_rivers_lake_centerlines, ne_10m_rivers_europe),
#   v data_raw jsou jen vybrané prvky a sloupce.
# Výběr měst: anglická Wikipedie, stav 2026-12-28, obyvatelé v hranicích města:
#   List of European cities by population within city limits (nad 1 milion),
#   List of cities in the European Union by population within city limits,
#   List of cities and towns in Russia by population, List of cities in Ukraine,
#   List of English districts by population; Oslo, Zürich a Brusel z jejich článků

invisible(Sys.setlocale("LC_CTYPE", "en_US.UTF-8"))   # jinak se rozbije diakritika
stopifnot(l10n_info()[["UTF-8"]])

library(sf)
library(jsonlite)
library(here)
sf_use_s2(FALSE)

staty_ne <- suppressWarnings(st_make_valid(st_read(here("priprava", "data_raw", "ne_staty.geojson"), quiet = TRUE)))
usa_ne   <- suppressWarnings(st_make_valid(st_read(here("priprava", "data_raw", "ne_usa.geojson"), quiet = TRUE)))
mesta_ne <- st_read(here("priprava", "data_raw", "ne_mesta.geojson"), quiet = TRUE)
pohori_ne <- suppressWarnings(st_make_valid(st_read(here("priprava", "data_raw", "ne_pohori.geojson"), quiet = TRUE)))
reky_ne   <- st_read(here("priprava", "data_raw", "ne_reky.geojson"), quiet = TRUE)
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
# EU, Norsko a Švýcarsko: na mapě modulu s městy EU jsou zvýrazněné.
eu_plus <- c("AUT", "BEL", "BGR", "HRV", "CYP", "CZE", "DNK", "EST", "FIN", "FRA", "DEU", "GRC", "HUN", "IRL",
             "ITA", "LVA", "LTU", "LUX", "MLT", "NLD", "POL", "PRT", "ROU", "SVK", "SVN", "ESP", "SWE", "NOR", "CHE")
stopifnot(length(eu_plus) == 27 + 2, all(eu_plus %in% staty$kod))
stopifnot(nrow(staty) == 47, !anyDuplicated(staty$kod), all(staty$kod %in% staty_ne$ADM0_A3))

# Hlavní města: zadá se město a hledá se stát. Chybí státy, které MM nechce ani mezi
# městy (na východ od Kyjeva: RUS, UKR, BLR, MDA, CYP, TUR), a Monako, San Marino
# a Vatikán, kde se město jmenuje stejně jako stát. Na mapě ale všechny jsou.
hlavni_mesta <- c(ALB = "Tirana", AND = "Andorra la Vella", BEL = "Brusel", BIH = "Sarajevo", BGR = "Sofie", MNE = "Podgorica",
            CZE = "Praha", DNK = "Kodaň", EST = "Tallinn", FIN = "Helsinky", FRA = "Paříž", HRV = "Záhřeb", IRL = "Dublin",
            ISL = "Reykjavík", ITA = "Řím", KOS = "Priština", LIE = "Vaduz", LTU = "Vilnius", LVA = "Riga",
            LUX = "Lucemburk", HUN = "Budapešť", MLT = "Valletta", DEU = "Berlín", NLD = "Amsterdam", NOR = "Oslo",
            POL = "Varšava", PRT = "Lisabon", AUT = "Vídeň", ROU = "Bukurešť", GRC = "Atény", MKD = "Skopje",
            SVK = "Bratislava", SVN = "Lublaň", GBR = "Londýn", SRB = "Bělehrad", ESP = "Madrid", SWE = "Stockholm",
            CHE = "Bern")
stopifnot(length(hlavni_mesta) == 47 - 9, all(names(hlavni_mesta) %in% staty$kod))

# ---- 2. Evropská města: seznam ------------------------------------------------
# Dva moduly z jedné tabulky (T = město do modulu patří):
#   evropa = města nad 700 tisíc obyvatel a největší město každého dalšího státu, bez
#            Ruska, Ukrajiny, Běloruska, Moldavska a Kypru (na východ od Kyjeva) a bez
#            států kreslených tečkou
#   eu     = 50 největších měst EU, Norska a Švýcarska. Poslední je Janov (566 247), pod
#            čarou zůstaly Drážďany (564 904). Z Norska se vejde Oslo (724 290), ze
#            Švýcarska nic, největší Curych má 440 935 obyvatel.
# Brusel se počítá jako celý region (1 249 597), jinak by hlavní město EU chybělo.
# ne = název v Natural Earth, mn = T: množné číslo (Atény jsou).
mesta <- read.csv(text = "nazev,ne,kod,mn,evropa,eu
Istanbul,Istanbul,TUR,F,T,F
Londýn,London,GBR,F,T,F
Berlín,Berlin,DEU,F,T,T
Madrid,Madrid,ESP,F,T,T
Řím,Rome,ITA,F,T,T
Paříž,Paris,FRA,F,T,T
Vídeň,Vienna,AUT,F,T,T
Hamburk,Hamburg,DEU,F,T,T
Varšava,Warsaw,POL,F,T,T
Barcelona,Barcelona,ESP,F,T,T
Bukurešť,Bucharest,ROU,F,T,T
Bělehrad,Belgrade,SRB,F,T,F
Budapešť,Budapest,HUN,F,T,T
Mnichov,Munich,DEU,F,T,T
Praha,Prague,CZE,F,T,T
Milán,Milan,ITA,F,T,T
Sofie,Sofia,BGR,F,T,T
Brusel,Brussels,BEL,F,T,T
Birmingham,Birmingham,GBR,F,T,F
Kolín nad Rýnem,Cologne,DEU,F,T,T
Stockholm,Stockholm,SWE,F,T,T
Amsterdam,Amsterdam,NLD,F,T,T
Neapol,Naples,ITA,F,T,T
Marseille,Marseille,FRA,F,T,T
Turín,Turin,ITA,F,T,T
Valencie,Valencia,ESP,F,T,T
Leeds,Leeds,GBR,F,T,F
Krakov,Kraków,POL,F,T,T
Záhřeb,Zagreb,HRV,F,T,T
Frankfurt nad Mohanem,Frankfurt,DEU,F,T,T
Oslo,Oslo,NOR,F,T,T
Zaragoza,Zaragoza,ESP,F,T,T
Sevilla,Seville,ESP,F,T,T
Helsinky,Helsinki,FIN,T,T,T
Rotterdam,Rotterdam,NLD,F,F,T
Vratislav,Wrocław,POL,F,F,T
Kodaň,København,DNK,F,T,T
Lisabon,Lisbon,PRT,F,T,T
Atény,Athens,GRC,T,T,T
Lodž,Łódź,POL,F,F,T
Palermo,Palermo,ITA,F,F,T
Düsseldorf,Düsseldorf,DEU,F,F,T
Vilnius,Vilnius,LTU,F,T,T
Göteborg,Göteborg,SWE,F,F,T
Stuttgart,Stuttgart,DEU,F,F,T
Lipsko,Leipzig,DEU,F,F,T
Málaga,Málaga,ESP,F,F,T
Dortmund,Dortmund,DEU,F,F,T
Dublin,Dublin,IRL,F,T,T
Riga,Riga,LVA,F,T,T
Brémy,Bremen,DEU,T,F,T
Essen,Essen,DEU,F,F,T
Antverpy,Antwerpen,BEL,T,F,T
Haag,The Hague,NLD,F,F,T
Janov,Genoa,ITA,F,F,T
Bratislava,Bratislava,SVK,F,T,F
Curych,Zürich,CHE,F,T,F
Tallinn,Tallinn,EST,F,T,F
Skopje,Skopje,MKD,F,T,F
Tirana,Tirana,ALB,F,T,F
Lublaň,Ljubljana,SVN,F,T,F
Sarajevo,Sarajevo,BIH,F,T,F
Priština,Pristina,KOS,F,T,F
Podgorica,Podgorica,MNE,F,T,F
Reykjavík,Reykjavík,ISL,F,T,F
Lucemburk,Luxembourg,LUX,F,T,F", colClasses = c(rep("character", 3), rep("logical", 3)), encoding = "UTF-8")
stopifnot(!anyDuplicated(mesta$nazev), sum(mesta$eu) == 50, all(mesta$kod[mesta$eu] %in% eu_plus))
# Kde Natural Earth město nenajde, vypíše se a skript skončí.
nalezeno <- match(paste(mesta$ne, mesta$kod), paste(mesta_ne$name, mesta_ne$adm0_a3))
if (anyNA(nalezeno)) stop("nenalezeno: ", paste(mesta$ne[is.na(nalezeno)], collapse = ", "))
# Bez města mají zůstat jen RUS, UKR, BLR, MDA a CYP.
cat("staty bez mesta:", setdiff(staty$kod[!staty$bod], mesta$kod[mesta$evropa]), "\n")

# ---- 2b. Pohoří a řeky Evropy: seznam ------------------------------------------
# Pohoří podle jmen v Natural Earth, řeky podle čísla rivernum, protože jeden tok tam
# mívá víc jmen (Donau, Danube) a horní Tisa žádné. Úseky 404794 a 403038 se v datech
# jmenují Elbe a Oder, ve skutečnosti jsou to Orlice a Opava, proto tu nejsou.
# Ruské a ukrajinské řeky a Kavkaz s Uralem chybí záměrně.
pohori_eu <- list(
  "Alpy" = "ALPS", "Karpaty" = c("CARPATHIAN MOUNTAINS", "Tatra Mts.", "Transylvanian Alps"), "Pyreneje" = "PYRENEES",
  "Apeniny" = "APPENNINI", "Skandinávské pohoří" = "KJØLEN MOUNTAINS", "Dinárské hory" = "Dinaric Alps",
  "Stará planina" = "Balkan Mts.", "Pindos" = "Pindus Mts.", "Kantaberské pohoří" = "Cord. Cantábrica",
  "Sierra Nevada" = "S. Nevada", "Jura" = "Jura", "Vogézy" = "Vosges", "Ardeny" = "Ardennes", "Harz" = "Harz",
  "Grampiany" = "Grampian Mts.")
reky_eu <- list(
  "Dunaj" = c(25, 38), "Rýn" = c(105, 140, 142, 150, 151), "Labe" = 160, "Odra" = 130, "Visla" = 166, "Rhôna" = 255,
  "Loira" = 178, "Seina" = 129, "Garonna" = 303, "Ebro" = 155, "Duero" = 304, "Tajo" = c(165, 198), "Guadiana" = 395,
  "Guadalquivir" = 723, "Pád" = 219, "Temže" = 302, "Tisa" = c(330, 363), "Sáva" = c(40306700, 494),
  "Dráva" = 303, "Mohan" = 721, "Mosela" = 534, "Máza" = c(970, 724), "Vezera" = 563, "Tibera" = 443)
mnozne_eu <- c("Alpy", "Karpaty", "Pyreneje", "Apeniny", "Dinárské hory", "Vogézy", "Ardeny", "Grampiany")
stopifnot(all(unlist(pohori_eu) %in% pohori_ne$name), all(unlist(reky_eu) %in% reky_ne$rivernum), all(mnozne_eu %in% names(pohori_eu)))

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
# Na pozadí jen evropské ostrovy, které nejsou samostatné státy (Faerské ostrovy, Man).
# Afrika, Blízký východ a Kavkaz se nekreslí.
pozadi_kody <- setdiff(staty_ne$ADM0_A3[staty_ne$CONTINENT == "Europe"], c(staty$kod, "ALD"))

# ---- 4. Evropa: projekce a výřez ----------------------------------------------
# EPSG:3035 (Lambert, zachovává plochy). Výřez od Islandu a Portugalska po východní
# hranici Ukrajiny a Kypr, od Malty po Nordkapp. Z Ruska a Turecka je vidět západní část.
hrube  <- st_as_sfc(st_bbox(c(xmin = -28, ymin = 30, xmax = 72, ymax = 76), crs = 4326))
evropa <- suppressWarnings(suppressMessages(st_transform(st_intersection(geo, hrube), 3035)))
names(evropa) <- names(geo)[lengths(suppressMessages(st_intersects(geo, hrube))) > 0]
body   <- st_transform(st_geometry(mesta_ne)[nalezeno], 3035)

# Západní okraj podle Islandu a Lisabonu (Portugalsko jako celek má i Azory a Madeiru).
vyrez <- c(xmin = min(st_bbox(evropa["ISL"])[["xmin"]], st_coordinates(body)[, 1]) - 90000,
           ymin = st_bbox(evropa[c("CYP", "MLT", "GRC")])[["ymin"]] - 60000,   # nejjižnější na mapě
           xmax = max(st_bbox(evropa["UKR"])[["xmax"]], st_bbox(evropa["CYP"])[["xmax"]]) + 25000,
           ymax = st_bbox(suppressWarnings(st_crop(evropa["NOR"], c(xmin = 4e6, ymin = 3e6, xmax = 5.4e6, ymax = 5.45e6))))[["ymax"]] + 40000)
vyrez_plocha <- st_as_sfc(st_bbox(vyrez, crs = st_crs(3035)))
evropa_jmena <- names(evropa)
evropa <- lapply(evropa_jmena, function(k) suppressWarnings(suppressMessages(st_intersection(st_make_valid(evropa[k]), vyrez_plocha))))
names(evropa) <- evropa_jmena
meritko_e <- 1000 / (vyrez[["xmax"]] - vyrez[["xmin"]])
vyska_e   <- round((vyrez[["ymax"]] - vyrez[["ymin"]]) * meritko_e)
# Mapy měst jsou výřezy téže mapy: kolem krajních měst zbude 130 km.
vyrez_mest <- function(vybrana) {
  b <- st_bbox(body[vybrana]) + c(-130000, -130000, 130000, 130000)
  x <- pmin(pmax(b[c("xmin", "xmax")], vyrez[["xmin"]]), vyrez[["xmax"]])
  y <- pmin(pmax(b[c("ymin", "ymax")], vyrez[["ymin"]]), vyrez[["ymax"]])
  round(c((x[1] - vyrez[["xmin"]]), (vyrez[["ymax"]] - y[2]), x[2] - x[1], y[2] - y[1]) * meritko_e, 1)
}
vyrez_evropa <- unname(vyrez_mest(mesta$evropa))
vyrez_eu     <- unname(vyrez_mest(mesta$eu))
cat("vyrez mest:", vyrez_evropa, " | EU:", vyrez_eu, "\n")
cat("Evropa: 1000 x", vyska_e, " | 1 jednotka =", round(1 / meritko_e), "m\n")

# Pohoří a řeky: stejná projekce, zjednodušeno na 2 km, oříznuto výřezem.
tvary_pr <- c(
  lapply(names(pohori_eu), function(k) suppressMessages(st_union(st_transform(pohori_ne[pohori_ne$name %in% pohori_eu[[k]], ], 3035)))),
  lapply(names(reky_eu), function(k) {
    r <- reky_ne[reky_ne$rivernum %in% reky_eu[[k]], ]
    # Číslo 303 mají v datech Garonna i Dráva, rozliší se podle jména.
    if (k == "Garonna") r <- r[r$name == "Garonne", ]
    # Dolní Dráva je v datech součástí Mury (208). Od soutoku u Legradu (16,88° v. d.)
    # po Dunaj se proto vezme z ní.
    if (k == "Dráva") {
      r <- r[r$name == "Drau", ]
      mura   <- st_coordinates(reky_ne[reky_ne$rivernum == 208, ])[, 1:2]
      soutok <- which.min((mura[, 1] - 16.88)^2 + (mura[, 2] - 46.31)^2)
      dolni  <- st_sfc(st_linestring(mura[soutok:nrow(mura), ]), crs = 4326)
      r <- st_sf(geometry = c(st_geometry(r), dolni))
    }
    st_line_merge(st_union(st_transform(r, 3035)))
  }))
tvary_pr <- lapply(tvary_pr, function(g) suppressMessages(st_intersection(st_simplify(g, dTolerance = 2000), vyrez_plocha)))
nazvy_pr <- c(names(pohori_eu), names(reky_eu))
polozky_pr <- vector("list", length(nazvy_pr))
for (i in seq_along(nazvy_pr)) {
  je_reka <- nazvy_pr[i] %in% names(reky_eu)
  kusy <- st_cast(st_cast(tvary_pr[[i]], if (je_reka) "MULTILINESTRING" else "MULTIPOLYGON"), if (je_reka) "LINESTRING" else "POLYGON")
  hlavni_kus <- kusy[which.max(if (je_reka) as.numeric(st_length(kusy)) else as.numeric(st_area(kusy)))]
  cesta <- ""
  for (kus in kusy) for (cara in if (je_reka) list(unclass(kus)) else kus) {
    x <- round((cara[, 1] - vyrez[["xmin"]]) * meritko_e, 1)
    y <- round((vyrez[["ymax"]] - cara[, 2]) * meritko_e, 1)
    if (!je_reka) { x <- x[-length(x)]; y <- y[-length(y)] }
    cesta <- paste0(cesta, "M", paste(x, y, sep = ",", collapse = "L"), if (je_reka) "" else "Z")
  }
  bod <- st_coordinates(if (je_reka) st_line_sample(hlavni_kus, sample = 0.5) else suppressWarnings(st_point_on_surface(hlavni_kus)))
  cat(sprintf("%-20s kusu: %d  %s\n", nazvy_pr[i], length(kusy),
              if (je_reka) sprintf("%.0f km", sum(as.numeric(st_length(kusy))) / 1000) else sprintf("%.0f km2", sum(as.numeric(st_area(kusy))) / 1e6)))
  polozky_pr[[i]] <- list(nazev = nazvy_pr[i], mn = nazvy_pr[i] %in% mnozne_eu, cara = je_reka,
                          ukol = if (je_reka) "Najdi řeku:" else "Najdi pohoří:",
                          stitek = c(round((bod[1] - vyrez[["xmin"]]) * meritko_e, 1), round((vyrez[["ymax"]] - bod[2]) * meritko_e, 1)),
                          cesta = cesta)
}
b <- st_bbox(do.call(c, lapply(tvary_pr, st_geometry)))
vyrez_pr <- unname(round(c(max(b[["xmin"]] - 60000 - vyrez[["xmin"]], 0), max(vyrez[["ymax"]] - b[["ymax"]] - 60000, 0),
                           b[["xmax"]] - b[["xmin"]] + 120000, b[["ymax"]] - b[["ymin"]] + 120000) * meritko_e, 1))
# Severní konec Skandinávského pohoří se uřízne, aby byl zbytek Evropy větší.
sever <- max(0, vyrez_pr[4] - vyrez_pr[3])
vyrez_pr[2] <- round(vyrez_pr[2] + sever, 1)
vyrez_pr[4] <- round(vyrez_pr[4] - sever, 1)
cat("vyrez pohori a rek:", vyrez_pr, "\n")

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
  p <- list(nazev = staty$nazev[i], mn = FALSE, eu = staty$kod[i] %in% eu_plus, stitek = s, cesta = cesty[i])
  if (staty$bod[i]) { p$bod <- TRUE; p$cesta <- sprintf("M%s,%sL%s,%s", s[1], s[2], s[1], s[2]) }
  if (staty$kod[i] %in% names(hlavni_mesta)) p$hlavni <- hlavni_mesta[[staty$kod[i]]]
  p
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
                           staty = polozky_statu,
                           mesta = polozky_mest[mesta$evropa], vyrez_mest = vyrez_evropa,
                           mesta_eu = polozky_mest[mesta$eu], vyrez_eu = vyrez_eu,
                           pohori_reky = polozky_pr, vyrez_pohori = vyrez_pr),
             usa = list(sirka = 1000, vyska = vyska_u, staty = polozky_usa))
writeLines(c("// Vygenerováno skriptem priprava/03_svet.R, neupravovat ručně.",
             "// Hranice a města: Natural Earth, volné dílo.",
             paste0("const SVET = ", toJSON(svet, auto_unbox = TRUE), ";")),
           here("mapa-svet.js"), useBytes = TRUE)
zapsano <- sub(";$", "", sub("^const SVET = ", "", readLines(here("mapa-svet.js"), encoding = "UTF-8")[3]))
stopifnot(identical(fromJSON(zapsano)$evropa$staty$nazev, staty$nazev), !grepl("<[0-9a-f]{2}>", zapsano))
cat("staty:", length(polozky_statu), " mesta:", sum(mesta$evropa), " mesta EU:", sum(mesta$eu), " hlavni mesta:", sum(sapply(polozky_statu, function(p) !is.null(p$hlavni))), " pohori a reky:", length(polozky_pr), " USA:", length(polozky_usa),
    " velikost [kB]:", round(file.size(here("mapa-svet.js")) / 1024), "\n")
sessionInfo()
