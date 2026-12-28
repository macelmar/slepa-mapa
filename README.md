# Slepá mapa Česka

Aplikace na procvičování zeměpisu. Ukáže název a hráč ho najde na slepé mapě. Po
klepnutí se dozví, jestli trefil, a správné místo se vyznačí zeleně. Tlačítkem
Další pokračuje. Mapa se zvětší roztažením dvou prstů, na počítači kolečkem myši.

| modul | počet | pro koho |
|---|---|---|
| Pohoří Česka | 13 | děti, 4. a 5. třída |
| Řeky Česka | 15 | děti, 4. a 5. třída |
| Kraje Česka | 14 | pokročilí |
| Státy Evropy | 47 | pokročilí |
| Města Evropy | 73 | pokročilí |
| Státy USA | 50 | pokročilí |

Aplikace počítá správné odpovědi v řadě a po chybě začne od nuly. Kdo zvládne
v řadě celý modul, dostane gratulaci a může pokračovat. Rekord, tedy nejdelší
řada, se ukládá v telefonu pro každý modul zvlášť.

Otevřít: https://macelmar.github.io/slepa-mapa/

## Uložení na plochu iPhonu

1. Otevři odkaz v Safari.
2. Klepni na Sdílet a vyber „Přidat na plochu“.

## Výběr pohoří a řek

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

## Výběr států a měst

- Státy Evropy: 43 členských států OSN, které leží v Evropě celé nebo zčásti, a k nim
  Vatikán, Kosovo, Kypr a Turecko. Gruzie, Arménie, Ázerbájdžán a Kazachstán
  chybí, protože se u nás učí jako Asie. Krym je zakreslený jako součást Ukrajiny.
  Šest nejmenších států je na mapě jako tečka.
- Města Evropy: všechna nad 700 tisíc obyvatel (v hranicích města) a největší město
  každého dalšího státu kromě těch šesti nejmenších. Brusel se počítá jako celý
  region. Počty obyvatel jsou z anglické Wikipedie, stav 28. 12. 2026
  ([seznam evropských měst](https://en.wikipedia.org/wiki/List_of_European_cities_by_population_within_city_limits),
  [seznam měst v EU](https://en.wikipedia.org/wiki/List_of_cities_in_the_European_Union_by_population_within_city_limits)).

## Soubory

| soubor | obsah |
|---|---|
| `index.html` | celá aplikace |
| `mapa-data.js` | Česko: obrys, pohoří, řeky, kraje; generuje `priprava/01_mapa.R` |
| `mapa-svet.js` | Evropa a USA; generuje `priprava/03_svet.R` |
| `priprava/01_mapa.R` | seznam pohoří a řek, převod do mapy |
| `priprava/02_ikona.R` | ikona na plochu |
| `priprava/03_svet.R` | seznam států a měst, převod do mapy |

Položka se přidá nebo ubere v seznamu v příslušném skriptu. Ten se potom spustí
z kořene projektu, například `Rscript priprava/01_mapa.R` (balíčky sf, jsonlite, here).

## Data mapy

Evropa a USA: [Natural Earth](https://www.naturalearthdata.com/), volné dílo.

Česko: ČÚZK, [Geomorfologické jednotky ČR](https://ags.cuzk.gov.cz/arcgis/rest/services/GeomorfologickeJednotky/MapServer),
[RÚIAN](https://ags.cuzk.gov.cz/arcgis/rest/services/RUIAN/MapServer)
a [Data200](https://ags.cuzk.gov.cz/arcgis/rest/services/DATA250/MapServer), staženo
28. 12. 2026, licence [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/deed.cs).
Hranice a toky jsou zjednodušené. Vltava je zakreslená i s Teplou Vltavou, Dyje
i s Moravskou Dyjí. Českomoravská vrchovina zahrnuje i Železné hory a Žďárské vrchy.
