# Balans lotu i katalog sprzętu

**Cel pierwszej wyprawy** to siedem trafień i oaza na 4 600 m. W [próbie przejścia](PROBA.md) trzy warianty sterowania dały 31–32 loty bez premii postaci, PB, reliktów i wsparcia partnera. Wynik pokazuje jedną drogę przez kampanię. Gracz może wybrać inne zakupy.

Wartości w tabelach odpowiadają [Data.gd](game/Data.gd). [Sim.gd](game/Sim.gd) wykonuje obliczenia co 1/60 s. [Main.gd](game/Main.gd) rozlicza postępy, a [Meta.gd](game/Meta.gd) odpowiada za postać i polarną część gry.

## Gdzie celować

Trafienie wymaga przelotu przez punkt przeciwnika na wysokości **co najwyżej** równej wartości w tabeli. Celów nie trzeba rozbijać w jednej próbie. Każdy pokonany znika na stałe. Po ominięciu najbliższej przeszkody można bić rekord i zarabiać, ale po brakujące trafienie trzeba wrócić w kolejnej próbie. Gra zalicza cele po kolei.

Asysta włącza się w ostatnich 3,5 s przed celem. Obniża tor lotu, gdy ptak jest wyżej niż 72% wysokości przeszkody. Ręczne sterowanie blokuje asystę na 0,85 s od ostatniego ruchu. Można ją wyłączyć w ustawieniach.

| Cel | Odcinek | Dystans (m) | Wysokość (m) | Siła | Premia ($) | EXP | PB | Dzień w teście |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Pan Słoma | Farma i łąki | 100 | 5 | 80 | 75 | 25 | 5 | 3 |
| Don Śmigło | Wietrzne wzgórza | 240 | 12 | 120 | 150 | 50 | 10 | 6 |
| Dziad Borowy | Las | 400 | 22 | 160 | 350 | 100 | 15 | 8 |
| Kapitan Mewa | Wybrzeże | 1 000 | 40 | 220 | 1 000 | 200 | 25 | 11 |
| Kraken | Morze | 2 200 | 75 | 280 | 2 500 | 400 | 50 | 18 |
| Baron Głaz | Skaliste klify | 3 250 | 120 | 340 | 5 000 | 750 | 75 | 24 |
| Faraon Piachu | Pustynia | 4 500 | 350 | 400 | 15 000 | 1 500 | 150 | 31 |

Do oazy pozostaje 100 m po Faraonie. Jeśli kurczak rozbije ostatni cel i spadnie przed metą, kolejna próba ma już wolną trasę.

### Uderzenia

**Siła = zaokrąglona w dół suma** iloczynu prędkości poziomej w km/h, mnożnika ładunku i mnożnika siły postaci oraz jednorazowej premii wybuchowej. Po wybuchu ładunek znika do końca próby. Przykładowo przy 180 km/h Kowadło daje 315 siły. Kraken pada, ale na Barona Głaza zabraknie 25.

| Siła względem progu | Zachowana prędkość pozioma |
| --- | --- |
| Mniej niż 100% | Kraksą kończy się lot |
| Od 100% do poniżej 125% | 40% |
| Od 125% do poniżej 150% | 65% |
| Od 150% do poniżej 200% | 85% |
| Co najmniej 200% | 100% |

## Co kupować w warsztacie

Każdy z czterech slotów mieści jedną część. Powrót do wcześniej kupionej części jest darmowy. Ceny oznaczają dolary z gry. Katalog liczy 60 pozycji, w tym cztery opcje startowe. Rampę i bak ulepsza się oddzielnie. Paliwo odnawia się bezpłatnie przed każdą próbą.

### Trzy paski ulepszeń

Koszt dotyczy przejścia o jeden poziom. Długość dodaje 7 km/h, wysokość daje 2,1 m wysokości startu i 0,85 s bazowego szybowania, paliwo dodaje 15% bazowej pojemności. Na poziomie zerowym start to 56 km/h z wysokości 3 m, przed uwzględnieniem części.

| Poziom | Długość ($) | Dodatek km/h | Wysokość ($) | Wybicie (m) | Paliwo ($) | Pojemność |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 25 | 7 | 30 | 5,1 | 50 | 115% |
| 2 | 60 | 14 | 70 | 7,2 | 95 | 130% |
| 3 | 130 | 21 | 145 | 9,3 | 170 | 145% |
| 4 | 280 | 28 | 290 | 11,4 | 325 | 160% |
| 5 | 560 | 35 | 600 | 13,5 | 720 | 175% |
| 6 | 1 000 | 42 | 1 150 | 15,6 | 1 350 | 190% |
| 7 | 1 750 | 49 | 2 100 | 17,7 | 2 300 | 205% |
| 8 | 2 800 | 56 | 3 600 | 19,8 | 3 900 | 220% |
| 9 | 4 700 | 63 | 5 900 | 21,9 | 6 400 | 235% |
| 10 | 7 600 | 70 | 9 100 | 24,0 | 9 900 | 250% |
| Suma | 18 905 | — | 22 985 | — | 25 210 | — |

### Pojazdy

Rozbieg trwa 1,45 s. Aktywne pojazdy nagradzają naciśnięcie **E** od 68% rozbiegu do krawędzi rampy. Poza tym oknem zostaje zwykła prędkość pojazdu. Oba dodatki sumujemy z podstawą i premią rampy przed przemnożeniem przez cechę prędkości.

| Pojazd | Cena ($) | Tryb | Start +km/h | Udane E +km/h |
| --- | --- | --- | --- | --- |
| Deska z płotu | 0 | pasywny | 0 | 0 |
| Skrzynka po jajach | 35 | pasywny | 13 | 0 |
| Hulajnoga | 100 | aktywny | 18 | 14 |
| Taczka sąsiada | 240 | pasywny | 30 | 0 |
| Narty na smalcu | 450 | aktywny | 27 | 24 |
| Wózek pocztowy | 800 | pasywny | 42 | 0 |
| Kosiarka turbo | 1 350 | aktywny | 40 | 26 |
| Ślizgacz z wanny | 2 200 | pasywny | 55 | 0 |
| Ciągnik bez kabiny | 3 700 | aktywny | 49 | 32 |
| Wagonik z kopalni | 5 900 | pasywny | 69 | 0 |
| Kurnik GT | 9 700 | aktywny | 65 | 41 |
| Bocian Express | 15 200 | pasywny | 88 | 0 |

### Skrzydła

Bazowy czas neutralnego lotu to 3,3 s plus dodatki skrzydeł i wysokości, przemnożone przez siłę nośną i korektę ładunku. Dopalacz, sterowanie, zderzenia i ślizg zmieniają rzeczywisty wynik. Powyżej limitu skrzydeł rośnie opór. Twarde ograniczenie w fazie lotu wynosi 116% limitu po premiach. Wirnik pozwala wznosić się o 28% mocniej przy mniejszej utracie prędkości poziomej.

| Skrzydła | Cena ($) | Rodzaj | Czas +s | Limit km/h |
| --- | --- | --- | --- | --- |
| Papier po maśle | 0 | szybowiec | 0 | 78 |
| Torba na chleb | 45 | szybowiec | 1,8 | 94 |
| Latawiec | 130 | szybowiec | 4 | 112 |
| Wiatraczek | 245 | wirnik | 6 | 102 |
| Parasol ogrodowy | 350 | szybowiec | 7 | 138 |
| Wiatrak z kuchni | 570 | wirnik | 10 | 128 |
| Obrus w kratę | 880 | szybowiec | 11 | 166 |
| Kacze lotki | 1 350 | szybowiec | 15 | 186 |
| Żyrokopter | 2 100 | wirnik | 20 | 167 |
| Skrzydło wydmowe | 3 000 | szybowiec | 21 | 209 |
| Żagiel z kutra | 4 100 | szybowiec | 25 | 217 |
| Śmigłowiec | 5 100 | wirnik | 31 | 195 |
| Albatros | 6 800 | szybowiec | 32 | 240 |
| Ważka | 8 700 | wirnik | 39 | 219 |
| Płaszczka | 10 600 | szybowiec | 40 | 265 |
| Helikopter ratunkowy | 13 400 | wirnik | 50 | 232 |
| Skrzydła bociana | 16 900 | szybowiec | 48 | 289 |
| Kondor polarny | 23 000 | szybowiec | 57 | 315 |

### Dopalacze

**Dozowany** ciągnie przy przytrzymanej spacji. **Ciągły** spala pozostałe paliwo po pierwszym uruchomieniu. **Impulsowy** wyzwala osobne ładunki co najmniej 0,22 s od siebie. Paliwo zwiększa czas lub liczbę strzałów, którą zaokrąglamy do najbliższej liczby całkowitej. Podane przyrosty dotyczą samego napędu przed utratą prędkości przez opór.

| Dopalacz | Cena ($) | Rodzaj | Przyrost km/h na sekundę lub impuls | Bazowy zapas |
| --- | --- | --- | --- | --- |
| Bez napędu | 0 | brak | 0 | 0 s |
| Gazowana oranżada | 65 | dozowany | 16 | 2,4 s |
| Korek od szampana | 150 | impuls | 19 | 3 impulsów |
| Rakieta z odpustu | 275 | ciągły | 27 | 3,8 s |
| Pompka rowerowa | 470 | dozowany | 20 | 4,6 s |
| Lemoniada XL | 740 | impuls | 29 | 4 impulsów |
| Proch z młyna | 1 120 | ciągły | 31 | 5,4 s |
| Dmuchawa do liści | 1 600 | dozowany | 23 | 6,6 s |
| Papryka chilli | 2 300 | impuls | 35 | 5 impulsów |
| Kometa z szopy | 3 200 | ciągły | 37 | 7,5 s |
| Turbina z suszarki | 4 300 | dozowany | 25 | 8,5 s |
| Wyrzutnia kolb | 5 900 | impuls | 39 | 6 impulsów |
| Rakieta na miód | 7 400 | ciągły | 44 | 10 s |
| Odrzutowy piecyk | 9 200 | dozowany | 31 | 12 s |
| Pióropusz | 11 500 | impuls | 46 | 7 impulsów |
| Rakieta słoneczna | 14 500 | ciągły | 55 | 14 s |
| Silnik odrzutowy | 18 200 | dozowany | 39 | 16 s |
| Pulsar | 22 600 | impuls | 57 | 9 impulsów |

### Gadżety i ładunki

Ciężar skraca czas bazowy szybowania. Faktyczna utrata dystansu zależy od prędkości i sterowania. Sprężyna odbija raz i zostawia 82% prędkości poziomej. Łagodny kontakt z ziemią pozwala wyhamować w ślizgu. Przy pionowej prędkości opadania przekraczającej jednocześnie 8 m/s i połowę prędkości poziomej następuje kraksa.

| Gadżet | Cena ($) | Mnożnik siły | Korekta czasu | Dodatkowy efekt |
| --- | --- | --- | --- | --- |
| Pusty hak | 0 | 1 | 0% | — |
| Worek kukurydzy | 40 | 1,15 | −3% | — |
| Parasolka | 95 | 1 | 0% | +15% czasu szybowania |
| Worek ziemniaków | 175 | 1,3 | −6% | — |
| Sprężyna z łóżka | 330 | 1 | 0% | Jedno odbicie od ziemi |
| Paleta cegieł | 630 | 1,5 | −10% | — |
| Dodatkowy zbiornik | 1 100 | 1 | 0% | +35% paliwa |
| Petarda | 1 800 | 1 | −2% | +75 siły na jedno trafienie |
| Kowadło | 3 200 | 1,75 | −15% | — |
| Silnik traktora | 6 900 | 2 | −20% | — |
| Beczka prochu | 10 800 | 1 | −4% | +165 siły na jedno trafienie |
| Fragment meteorytu | 16 500 | 2,5 | −30% | — |

## Rozliczenie próby

- Dystans przed przeliczeniem skali mapy daje 0,46 $/m. Największa wysokość daje 1,20 $/m, czas od zejścia z rampy do zatrzymania 1,80 $/s, a najwyższa prędkość pozioma 0,18 $ za każdy km/h.
- Każdy składnik zaokrąglamy w dół, stosujemy mnożnik zarobków i ponownie zaokrąglamy w dół. Premie za przeszkody, zlecenia i zadania dodajemy osobno.
- EXP za próbę to część całkowita z sumy dystansu bazowego podzielonego przez 13 i czasu pomnożonego przez 0,8. Minimum to 3 EXP. Trafienia dają dodatkowy EXP.
- **Przykład pierwszego lotu bez sterowania** daje 56 m i 47 $. Wystarczy na wydłużenie rampy za 25 $ albo na skrzynkę po jajach za 35 $.
- Przerwanie próby przed wynikiem pomija rozliczenie. Lokalny pojedynek nie zmienia kampanii. W LAN każdy zachowuje własne wyniki.

### Wyzwania i sklep bonusowy

Każde z 12 wyzwań wypłaca PB automatycznie jeden raz. Kolejne progi to pierwszy lot (5), 100 m (5), 150 km/h (10), 35 m wysokości (10), 30 sekund (15), 1 000 m (20), 2 200 m (25), 100 m wysokości (25), Faraon (40), oaza (50), polarny boss (50) i 10 000 m w Akcie II (75). Kolejność zdobywania jest dowolna. Siedem celów kampanii daje dodatkowo 330 PB.

| Zakup | Cena w PB | Stała premia |
| --- | --- | --- |
| Smar do kół | 15 | +5% prędkości startu i limitu skrzydeł |
| Kieszonkowy bak | 30 | +15% paliwa |
| Druga para piór | 50 | +8% czasu szybowania |
| Stalowy dziób | 75 | +10% siły uderzenia |
| Złota grzęda | 100 | +20% zarobków za parametry lotu |

Pełny sklep kosztuje 270 PB. Każdy bonus można kupić raz. Szczegóły dalszej progresji zawiera [opis Aktu II i postaci](META.md).
