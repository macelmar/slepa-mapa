# 02_ikona.R
# Nakreslí ikonu na plochu iPhonu: obrys ČR a před ním hora se sněhem.
# Spuštění z kořene projektu: Rscript priprava/02_ikona.R  (až po 01_mapa.R)

library(jsonlite)
library(here)

# Obrys ČR se vezme z hotových dat aplikace (řádek "const MAPA = {...};").
radek <- grep("^const MAPA", readLines(here("mapa-data.js"), encoding = "UTF-8"), value = TRUE)
mapa  <- fromJSON(sub(";$", "", sub("^const MAPA = ", "", radek)), simplifyVector = FALSE)
body  <- strsplit(gsub("[MZ]", "", mapa$obrys), "L")[[1]]
xy    <- do.call(rbind, lapply(strsplit(body, ","), as.numeric))

# Kreslí se do čtverce 0-100; iOS si rohy zaoblí sám.
cr_x <- xy[, 1] / 1000 * 84 + 8
cr_y <- 79 - xy[, 2] / 1000 * 84

for (velikost in c(180, 512)) {
  png(here(paste0("ikona-", velikost, ".png")), width = velikost, height = velikost, bg = "#2f7f63", type = "quartz")
  par(mar = c(0, 0, 0, 0), xaxs = "i", yaxs = "i")
  plot.new()
  plot.window(c(0, 100), c(0, 100))
  polygon(cr_x, cr_y, col = "#f7f5ea", border = NA)
  polygon(c(44, 67, 90), c(20, 55, 20), col = "#a98a57", border = NA)
  polygon(c(16, 43, 70), c(20, 66, 20), col = "#8a6d3f", border = NA)
  polygon(c(33.6, 43, 52.4, 47, 43, 39), c(50, 66, 50, 53, 48, 53), col = "#ffffff", border = NA)
  invisible(dev.off())
}
print(file.info(here(c("ikona-180.png", "ikona-512.png")))["size"])
sessionInfo()
