# Slepá mapa Česka

Aplikace na procvičování zeměpisu. Ukáže název a hráč ho najde na slepé mapě. Po
klepnutí se dozví, jestli trefil, a správné místo se vyznačí zeleně. Tlačítkem
Další pokračuje. Mapa se zvětší roztažením dvou prstů, na počítači kolečkem myši.

| modul | počet | část |
|---|---|---|
| Pohoří Česka | 13 | základní |
| Řeky Česka | 15 | základní |
| Kraje Česka | 14 | základní |
| Města Česka | 30 | základní |
| Státy Evropy | 47 | pokročilé |
| Města Evropy | 51 | pokročilé |
| Města EU+ | 50 | pokročilé |
| Státy USA | 50 | pokročilé |
| Celé Česko | 72 | všechno dohromady |
| Celá Evropa | 98 | všechno dohromady |

V módu Celé Česko se střídají pohoří, řeky, kraje a města, v módu Celá Evropa státy
a města. Mapa se přepíná podle otázky.

Aplikace počítá správné odpovědi v řadě a po chybě začne od nuly. Kdo zvládne
v řadě celý modul, dostane gratulaci a může pokračovat. Rekord, tedy nejdelší
řada, se ukládá v telefonu pro každý modul zvlášť.

Otevřít: https://macelmar.github.io/slepa-mapa/

## Uložení na plochu iPhonu

1. Otevři odkaz v Safari.
2. Klepni na Sdílet a vyber „Přidat na plochu“.
3. Jednou aplikaci z plochy otevři s internetem. Uloží se do telefonu a dál funguje
   i bez připojení. Nová verze se stáhne sama a ukáže se při dalším otevření.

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

- Města Česka: 30 největších podle [Demografické ročenky měst ČSÚ](https://csu.gov.cz/produkty/demograficka-rocenka-mest-2016-2025),
  stav k 31. 12. 2025. Poslední je Znojmo (33 989 obyvatel), první pod čarou Třinec (33 523).
- Státy Evropy: 43 členských států OSN, které leží v Evropě celé nebo zčásti, a k nim
  Vatikán, Kosovo, Kypr a Turecko. Gruzie, Arménie, Ázerbájdžán a Kazachstán
  chybí, protože se u nás učí jako Asie. Krym je zakreslený jako součást Ukrajiny.
  Šest nejmenších států je na mapě jako tečka.
- Města Evropy: všechna nad 700 tisíc obyvatel (v hranicích města) a největší město
  každého dalšího státu. Chybí Rusko, Ukrajina, Bělorusko, Moldavsko a Kypr, které leží
  na východě, a šest nejmenších států.
- Města EU+: 50 největších měst Evropské unie, Norska a Švýcarska. Poslední je Janov
  (566 247 obyvatel), první pod čarou Drážďany (564 904). Z Norska se vešlo Oslo, ze
  Švýcarska žádné město, největší Curych má 440 935 obyvatel.
- Brusel se v obou modulech počítá jako celý region. Počty obyvatel jsou z anglické
  Wikipedie, stav 28. a 29. 12. 2026
  ([seznam evropských měst](https://en.wikipedia.org/wiki/List_of_European_cities_by_population_within_city_limits),
  [seznam měst v EU](https://en.wikipedia.org/wiki/List_of_cities_in_the_European_Union_by_population_within_city_limits)).
- Mapa Evropy končí na východní hranici Ukrajiny. Z Ruska a Turecka je vidět západní
  část, Afrika a Blízký východ se nekreslí.

## Soubory

| soubor | obsah |
|---|---|
| `index.html` | celá aplikace |
| `mapa-data.js` | Česko: obrys, pohoří, řeky, kraje, města; generuje `priprava/01_mapa.R` |
| `mapa-svet.js` | Evropa a USA; generuje `priprava/03_svet.R` |
| `sw.js` | fungování bez internetu; generuje `priprava/04_offline.R` |
| `priprava/01_mapa.R` | seznam pohoří, řek a měst Česka, převod do mapy |
| `priprava/02_ikona.R` | ikona na plochu |
| `priprava/03_svet.R` | seznam států a měst, převod do mapy |
| `priprava/04_offline.R` | označení verze, spustit před každým nahráním |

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
