# Postać i wyprawy polarne

W kampanii można lecieć solo albo we dwójkę przez LAN na komputerach. Klawisz **F** wysyła partnerowi porcję paliwa. Każdy pilot zachowuje własny postęp. Ekwipunek jest lokalny, a wymiana przez Steam pozostaje w planie. Reguły rozwoju znajdują się w `game/progression/Expeditions.gd`.

## Od pierwszego lotu

Poziom postaci wynosi `1 + floor(√(EXP / 75))`. Pierwszy awans następuje przy 75 EXP, kolejny przy 300 EXP. Na początku gracz ma poziom 1 i zero punktów. Każdy awans daje jeden punkt do wydania w **Postaci**. Wolne punkty to liczba zdobytych poziomów ponad pierwszy, pomniejszona o już wydane punkty.

- Punkty można dodać do zapasu paliwa, prędkości, siły nośnej, siły uderzenia albo zarobków z lotu. Rozdziela się je po jednym lub po pięć. „Rozdaj od nowa” bezpłatnie zwraca wszystkie przydzielone punkty.
- Przy `p` punktach jedna cecha dostaje `0,24 × (√(1 + p / 20) − 1)` premii. Pierwszy punkt daje około 0,59%, dziesięć punktów daje 5,39%, a sto daje 34,79%.
- Premie punktów, reliktów i ulepszeń założonych przedmiotów sumują się w obrębie cechy. Kolumna „Łącznie” obejmuje te trzy źródła. Sklep za PB jest rozliczany osobno.
- Prędkość wpływa na wyjazd z rampy i limit skrzydeł. Siła nośna wpływa na czas szybowania. Premia zarobków obejmuje cztery składniki wyniku lotu. Wypłaty za trafienia i zadania mają stałą wartość.
- W lokalnym pojedynku moduł zwraca podstawowe mnożniki i biały kolor. Nie przyznaje skrzynek, serc ani postępu zadań.

## Skrzynki i kolekcja

W obu aktach każdy rozliczony lot w kampanii daje **2% szans na jedną skrzynkę**. To średnio jedna na 50 lotów. Losowania są niezależne, więc pięćdziesiąty lot niczego nie gwarantuje. Dostępne skrzynki widać w Postaci. Otwarcie nie wymaga klucza.

Każda skrzynka zawiera jeden losowy brakujący przedmiot. Początkowa pula obejmuje pięć reliktów oraz pięć dodatkowych kolorów upierzenia. Każdy brakujący przedmiot ma jednakową szansę. Po zebraniu kompletu kolejna skrzynka daje 3 000 $. W tej wersji kolekcja jest częścią lokalnego zapisu.

| Relikt | Stały efekt w kampanii |
| --- | --- |
| Korek z beczki | +25% paliwa |
| Pióro bociana | +8% prędkości |
| Latawiec dziadka | +10% siły nośnej |
| Sprężyna z traktora | +12% siły uderzenia |
| Złote jajo | +15% zarobków z lotu |

Relikty działają od chwili znalezienia i każdy liczy się tylko raz. Skórki zmieniają wyłącznie kolor. Podstawowy wariant Śnieżny jest dostępny od początku. Z odblokowanych kolorów można wybrać Cytrynowy, Miętowy, Wrzosowy, Błękitny lub Malinowy.

## Akt II i skala mapy

Po pokonaniu Faraona Piachu i dotarciu do oazy odblokujesz **Ekspedycje**. Tu wybierzesz trasę na Antarktydę albo pojedynek z morsem i sprawdzisz zadania dzienne oraz kontrakty.

**Każdą wyprawę zaczynasz na farmie.** Na planie lotu zobaczysz kolejne krainy i cel. Znowu przelecisz nad lasem, morzem, klifami i pustynią. Siedmiu pokonanych przeciwników z Aktu I już nie wróci. Po 6 000 m miniesz oazę bez lądowania. Dalej czekają Ocean Południowy i lód. Żeby dotrzeć do mety na biegunie południowym, pokonaj na mapie **5 000 000 m w jednym locie**.

Mnożnik działa **dopiero za oazą**. Zaczynasz od ×1. Każdy lot w Akcie II bez bossa na co najmniej 3 000 m podnosi mnożnik następnej wyprawy o 0,1. Próg 3 000 m wypada nad morzem, jeszcze przed pustynią. Po dziesięciu takich lotach masz ×2. Jeśli wtedy przelecisz 7 000 m, licznik pokaże 8 000 m. Gra policzy pierwsze 6 000 m zwyczajnie, a ostatni kilometr podwójnie.

Dystans na mapie liczy się do rekordu, zadań i kontraktów. Pieniądze za dystans oraz EXP zależą od drogi przed przeliczeniem.

### Zadania na dziś

Codziennie są dostępne trzy kolejne pozycje z poniższej listy. Pierwszy indeks to reszta z dzielenia numeru dnia UTC od początku epoki Unix przez sześć, licząc od zera. Po ostatniej pozycji wraca pierwsza. Nowy dzień według zegara urządzenia zeruje postęp całej trójki. Podczas gry zestaw jest sprawdzany po locie i przy wejściu do Ekspedycji. Nagroda wpływa automatycznie po wykonaniu zadania, raz na dzień.

| Zadanie | Warunek | Nagroda |
| --- | --- | --- |
| Poczta lotnicza | Ukończ trzy loty. | 1 800 $ |
| Między chmurami | Osiągnij 90 m wysokości. | 1 400 $ |
| Patrol wybrzeża | Pokonaj łącznie 8 000 m. | 2 200 $ |
| Latający kurnik | Utrzymaj lot przez 15 s. | 1 200 $ |
| Długi skok | Pokonaj 3 000 m w pojedynczej próbie. | 2 000 $ |
| Paliwo na powrót | Pokonaj 1 500 m z założonym dopalaczem i zachowaj co najmniej 25% paliwa. | 2 000 $ |

### Kontrakty

Jednocześnie można przyjąć jeden kontrakt. Zmiana lub wstrzymanie zlecenia zachowuje dotychczasowe zaliczenia. Po wypłacie gracz może ponownie przyjąć to samo zlecenie. Kontrakty zachowują postęp po zmianie dnia UTC.

| Kontrakt | Warunek | Nagroda |
| --- | --- | --- |
| Cicha przesyłka | Dwa loty na co najmniej 1 500 m bez założonego dopalacza. | 4 000 $ |
| Pogoda pod psem | Trzy loty na wysokość co najmniej 80 m z gadżetem Parasolka. | 4 700 $ |
| Odwet na morsie | Jedno zwycięstwo nad dowolnym bossem z przedmiotem typu ładunek, np. Kowadłem. | 2 800 $ |

### Bossowie i serca

Wybierz **Wyzwij**, żeby ustawić na trasie jednego morsa. Plan lotu pokaże jego położenie, wysokość i wymaganą siłę uderzenia. Na czas polowania skala wynosi ×1 i nie rośnie. Pokonanie morsa kończy lot i daje jedno serce oraz premię z tabeli. Boss pozostaje wybrany do kolejnej próby. Przycisk **Zdejmij** przywraca trasę na Antarktydę i dotychczasową skalę. Siedem przeszkód Aktu I nie daje serc.

| Boss | Odcinek | Od farmy | Od oazy | Wysokość | Próg siły | Premia | EXP |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Pan Wąs | Kry lodowe | 7 250 m | 1 250 m | 620 m | 220 | 600 $ | 60 |
| Baron Kieł | Fiordy | 8 650 m | 2 650 m | 600 m | 320 | 1 150 $ | 115 |
| Król Lodowca | Lodowiec | 10 100 m | 4 100 m | 560 m | 450 | 2 000 $ | 200 |

### Ulepszanie wyposażenia

W Akcie II otwórz katalog i wybierz ulepszenie założonego przedmiotu. Poziom jest zapisywany osobno dla każdego modelu i zostaje zachowany po jego odłożeniu. Pusty hak i brak napędu nie podlegają ulepszeniu.

| Rodzaj sprzętu | Wzmacniana cecha |
| --- | --- |
| Pojazdy | Prędkość |
| Skrzydła, Parasolka i Sprężyna z łóżka | Siła nośna |
| Dopalacze i Dodatkowy zbiornik | Paliwo |
| Ładunki, Petarda i Beczka prochu | Siła uderzenia |

Za wejście na poziom `n` płaci się `500 × n × (n + 1)` dolarów. Do +10 każdy poziom daje 2 punkty procentowe. Dalszy rozwój nie ma ustalonego limitu. Każde kolejne ulepszenie pochłania też jedno serce. Od +11 całkowita premia przedmiotu to `0,20 + 0,24 × (√(1 + (n − 10) / 12) − 1)`. Przyrosty stopniowo maleją.

| Poziom docelowy | Koszt kroku | Serca za krok | Cała premia przedmiotu |
| --- | --- | --- | --- |
| +1 | 1 000 $ | 0 | 2% |
| +5 | 15 000 $ | 0 | 10% |
| +10 | 55 000 $ | 0 | 20% |
| +11 | 66 000 $ | 1 | 20,98% |
| +20 | 210 000 $ | 1 | 28,50% |

Łączny koszt przejścia od +0 do +10 na jednym przedmiocie wynosi 220 000 $. Zakup wymaga pełnej kwoty i, od +11, dostępnego serca. Gdy któregoś z tych zasobów brakuje, gra nie pobiera opłaty.
