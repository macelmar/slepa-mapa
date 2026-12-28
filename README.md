# Slepá mapa Česka

Aplikace na procvičování zeměpisu pro děti kolem 10 let. Má dvě části, pohoří
a řeky. Ukáže název a dítě ho najde na slepé mapě. Po klepnutí se dozví, jestli
trefilo, a správné místo se vyznačí zeleně. Tlačítkem Další pokračuje.

Aplikace počítá správné odpovědi v řadě a po chybě začne od nuly. Když dítě
zvládne v řadě všechna pohoří nebo všechny řeky, dostane gratulaci a může
pokračovat. Rekord, tedy nejdelší řada, se ukládá v telefonu.

Otevřít: https://macelmar.github.io/slepa-mapa/

## Uložení na plochu iPhonu

1. Otevři odkaz v Safari.
2. Klepni na Sdílet a vyber „Přidat na plochu“.

## Co se procvičuje

Rámcový vzdělávací program (RVP ZV) žádný seznam pohoří ani řek nepředepisuje.
Výběr vychází z materiálů Metodického portálu RVP, který provozuje Národní
pedagogický institut, organizace MŠMT. Všechny použité pracovní listy portál řadí
do předmětu Člověk a jeho svět, 1. stupeň, 2. období, tedy do 4. a 5. třídy:

- Pohoří (13): všechna z pracovního listu [Pohoří, hory a nížiny ČR](https://mojeedu.npi.cz/produkt/pohori-hory-a-niziny-cr-dum-d826).
- Řeky (15): osm z [hodiny vlastivědy pro 4. ročník](https://mojeedu.npi.cz/produkt/povrch-vodstvo-mesta-a-vyvozeni-pojmu-pocasi-a-podnebi-ve-4-rocniku-portal-237)
  (Vltava, Labe, Morava, Odra, Berounka, Sázava, Ohře, Dyje) a sedm dalších, které
  jsou zároveň v pracovních listech [Řeky a jejich přítoky](https://mojeedu.npi.cz/produkt/reky-a-jejich-pritoky-dum-d827)
  a [Vodstvo ČR](https://mojeedu.npi.cz/produkt/vodstvo-cr-dum-d356)
  (Jizera, Otava, Lužnice, Svratka, Svitava, Jihlava, Opava).

## Soubory

| soubor | obsah |
|---|---|
| `index.html` | celá aplikace |
| `mapa-data.js` | obrys Česka, pohoří a řeky, generuje `priprava/01_mapa.R` |
| `priprava/01_mapa.R` | seznam pohoří a řek, převod do mapy |
| `priprava/02_ikona.R` | ikona na plochu |

Položka se přidá nebo ubere v seznamu v `priprava/01_mapa.R`. Potom se skript
spustí z kořene projektu: `Rscript priprava/01_mapa.R` (balíčky sf, jsonlite, here).

## Data mapy

Zdroj: ČÚZK, [Geomorfologické jednotky ČR](https://ags.cuzk.gov.cz/arcgis/rest/services/GeomorfologickeJednotky/MapServer)
a [Data200](https://ags.cuzk.gov.cz/arcgis/rest/services/DATA250/MapServer), staženo
28. 12. 2026, licence [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/deed.cs).
Hranice a toky jsou zjednodušené. Vltava je zakreslená i s Teplou Vltavou, Dyje
i s Moravskou Dyjí. Českomoravská vrchovina zahrnuje i Železné hory a Žďárské vrchy.
