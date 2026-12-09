# Analiza terminowości dostaw w e-commerce (Olist)
Analiza ok. 100 tys. zamówień z brazylijskiego marketplace Olist (2016–2018): jak często dostawy są spóźnione, gdzie w procesie tracimy czas i jak opóźnienia wpływają na zadowolenie klientów.

> **Status:** w toku. 
Zrobione: środowisko, import danych, schemat, profil danych. W kolejnych blokach: analiza SQL, dashboard

## Problem biznesowy
W e-commerce obietnica dostawy to część produktu. Spóźnione paczki obniżają oceny, zwiększają liczbę reklamacji i ryzyko utraty klienta. Celem projektu jest wskazanie, **gdzie** (etap procesu, region, kategoria, sprzedawca)
powstają opóźnienia i **co** zespół logistyki powinien zrobić w pierwszej kolejności. Szczególnie skupię się na przekazaniu paczki przewoźnikowi.

## Kluczowe wnioski
TBD (uzupełnię po analizie).


## Dane
- **Źródło:** (https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- **Zakres:** 99 441 zamówień, 9 tabel, lata 2016–2018
- **Licencja:** CC BY-NC-SA 4.0 (użycie niekomercyjne, na tej samej licencji). Dane **nie są** częścią repozytorium.
- **Jak pobrać:** zobacz (data/README.md)
Schemat relacji: (docs/schema.md)

## Pytania analityczne i hipotezy
| # | Pytanie | Hipoteza |
|---|---|---|
| 1 | Jaki odsetek zamówień dostarczono po terminie i jak to się zmienia w czasie? | Opóźnienia rosną w szczycie sprzedaży |
| 2 | Który etap procesu najbardziej wydłuża dostawę? | Największy udział ma transport, największą zmienność przekazanie paczki |
| 3 | Jak opóźnienie wpływa na ocenę klienta? | Opóźnione zamówienia mają wyraźnie niższe oceny |
| 4 | W których stanach i kategoriach opóźnienia są największe? | Odległe stany mają więcej opóźnień |
| 5 | Czy mała grupa sprzedawców generuje większość opóźnień? | Tak (zasada Pareto) |

## Profil danych
Pierwszy przegląd danych zamówień, pozycji i płatności: kontrola jakości, trend opóźnień dostaw i koncentracja opóźnień po stanach. Pełny plik roboczy trzymam lokalnie (licencja źródła). W repo jest wersja okrojona do wyników zbiorczych: reports/01_profil_danych_lite.xlsx

### Kontrola jakości
| Dane | Wiersze w źródle | Po przekształceniu | Duplikaty klucza | Status |
|---|---|---|---|---|
| Zamówienia | X | X | 0 | OK |
| Pozycje | X | X | 0 | OK |
| Płatności (poziom zamówienia) | X | X | 0 | OK |

Pełny dziennik problemów i decyzji: docs/data_quality_log.md

### Wstępne obserwacje
- **Pytanie 1 (odsetek spóźnień):** 8,11% dostarczonych zamówień przyszło po terminie. Najwyższy odsetek w miesiącu 2018-03 (21,4% z 7001 zamówień).
- **Pytanie 2 (etapy):** średnio najdłużej trwa etap transportu (9,33 dnia), a względnie najbardziej zmienny jest etap zatwierdzenia (współczynnik zmienności 2,5).
![Odsetek spóźnień wg miesiąca](reports/img/trend.png)
![Pareto spóźnień wg stanu](reports/img/pareto.png)

### Hipotezy: stan na dziś
| # | Hipoteza | Werdykt | Podstawa |
|---|---|---|---|
| 1 | Opóźnienia rosną w szczycie sprzedaży | Niejednoznaczna | W listopadzie wystąpił widoczny wzrost opóźnień (14,3%). Lecz największy wzrost przypada na luty (16,0%) i marzec 2018 (21,4%). Zakres jest zbyt mały, aby potwierdzić hipotezę. |
| 2a | Transport zajmuje najwięcej czasu | Potwierdzona | 74% sum średnich |
| 2b | Przekazanie paczki jest najbardziej zmienne | Obalona | Współczynnik zmienności dla przekazania wynosił 1.27, gdzie zmienność etapu zatwierdzenia jest średnio na poziomie 2,5 |

### Ograniczenia
- Miesiące z mniej niż 30 zamówieniami pominięto na wykresie trendu (2 zamówienia).
- W danych jest jeden pełny listopad (2017), więc powtarzalności szczytu nie da się ocenić.
- Obserwacje opisują zależności w danych, a nie przyczyny.

## Definicje metryk
- **Dostarczone:** `order_status = 'delivered'` i niepusta data dostawy
- **Opóźnione:** data dostawy późniejsza niż obiecana
- **Czas dostawy:** dni od zakupu do dostawy

## Narzędzia i jak odtworzyć
SQL Server (T-SQL, widoki zastępujące zapytania Power Query), LibreOffice Calc, Git. Kroki: załaduj dane (blok 0), uruchom skrypty `sql/13` do `sql/15`, wyeksportuj widoki do `.xlsx` i złóż skoroszyt według opisu w `docs/`.

## Struktura repozytorium
```text
├── data/
 # instrukcja pobrania (bez danych)
├── docs/
 # schemat, dziennik jakości danych
├── sql/
 # skrypty SQL w kolejności wykonywania
└── reports/
 # dashboard, zrzuty ekranu
```

## Jak odtworzyć analizę
1. Pobierz dane zgodnie z `data/README.md`.
2. Utwórz bazę i załaduj tabele (`sql/00_create_database.sql`, import CSV).
3. Uruchom skrypty z folderu `sql/` w kolejności numerów.

## Dziennik jakości danych
Zobacz (docs/data_quality_log.md)

## Plan
- [x] Blok 0: środowisko, repo, schemat, szkic README
- [x] Blok 1: czyszczenie i walidacja danych
- [ ] Blok 2: analiza w SQL
- [ ] Blok 3: dashboard Tableau
- [ ] Blok 4: rekomendacje i podsumowanie
