# Slepá mapa: česká pohoří

Aplikace na procvičování zeměpisu pro děti kolem 10 let. Ukáže název pohoří
a dítě ho najde na slepé mapě Česka. Po klepnutí se dozví, jestli trefilo,
a na mapě se zeleně vyznačí správné místo. Tlačítkem Další pokračuje.
V mapě je 31 pohoří.

Otevřít: https://macelmar.github.io/pohori/

## Uložení na plochu iPhonu

1. Otevři odkaz v Safari.
2. Klepni na Sdílet a vyber „Přidat na plochu“.

## Soubory

| soubor | obsah |
|---|---|
| `index.html` | celá aplikace |
| `mapa-data.js` | obrys Česka a pohoří, generuje `priprava/01_mapa.R` |
| `priprava/01_mapa.R` | seznam pohoří a převod hranic do mapy |
| `priprava/02_ikona.R` | ikona na plochu |

Pohoří se přidá nebo ubere v seznamu v `priprava/01_mapa.R`. Potom se skript
spustí z kořene projektu: `Rscript priprava/01_mapa.R` (balíčky sf, jsonlite, here).

## Hranice pohoří

Zdroj: [ČÚZK, Geomorfologické jednotky ČR](https://ags.cuzk.gov.cz/arcgis/rest/services/GeomorfologickeJednotky/MapServer),
staženo 28. 12. 2026, licence [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/deed.cs).
Hranice jsou zjednodušené. Brdy, Žďárské vrchy, Hostýnské vrchy a Vsetínské vrchy
jsou v datech vedené jako podcelky, ostatní pohoří jako celky. Pálava odpovídá
Mikulovské vrchovině. Žďárské vrchy a Železné hory patří do Českomoravské
vrchoviny, proto se při jejím hledání uznají také.
