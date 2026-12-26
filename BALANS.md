# Balans lotu i katalog sprzętu

**Cel pierwszej wyprawy** to pokonanie siedmiu przeciwników i dotarcie do oazy na 6 000 m. W [próbie przejścia](PROBA.md) trzy warianty sterowania dały 39–40 lotów bez premii postaci, PB, reliktów i wsparcia partnera. Wynik pokazuje jedną drogę przez kampanię. Gracz może wybrać inne zakupy.

Wartości w tabelach odpowiadają [Data.gd](game/Data.gd). [Sim.gd](game/Sim.gd) wykonuje obliczenia co 1/60 s. [Main.gd](game/Main.gd) rozlicza postępy, a [Meta.gd](game/Meta.gd) odpowiada za postać i polarną część gry.

## Gdzie celować

Trafienie wymaga przelotu przez punkt przeciwnika na wysokości **co najwyżej** równej wartości w tabeli. Celów nie trzeba rozbijać w jednej próbie. Każdy pokonany znika na stałe. Po ominięciu najbliższej przeszkody można bić rekord i zarabiać, ale po brakujące trafienie trzeba wrócić w kolejnej próbie. Gra zalicza cele po kolei.

### Sterowanie i asysta

- **A, W, ← lub ↑** podnoszą dziób. **D, → lub ↓** go opuszczają. Krótki ruch wystarcza do korekty. Po puszczeniu klawisza ster utrzymuje ustawienie. **S** ustawia ster w pozycji neutralnej. Tor lotu prostuje się stopniowo.
- **Lewy przycisk myszy** pozwala wskazać kierunek przed dziobem. Po puszczeniu maszyna utrzymuje ustawienie. **Prawy przycisk** wyrównuje ster.
- **Papier po maśle** pozwala wychylić ster o 7° w dół i 12° w górę. Przytrzymanie klawisza nadal daje czas na reakcję. Po założeniu dowolnych kupionych skrzydeł lub wirnika zakres rośnie do 57° w dół i 50° w górę.
- Bazowa szybkość zmiany kąta klawiaturą rośnie z 24°/s do 66°/s przy przytrzymaniu klawisza w jednym kierunku. Mysz prowadzi ster w stronę wskaźnika z bazową prędkością 78°/s. Wirniki reagują szybciej. Po przekroczeniu 82% limitu prędkości skrzydeł ster reaguje coraz wolniej, maksymalnie o 25%.
- **Asysta** pomaga obniżyć lot tylko na neutralnym sterze, po upływie 1,35 s od ostatniej ręcznej korekty. Działa, gdy do najbliższego celu pozostało mniej niż 5 s przy bieżącej prędkości, a kurczak jest powyżej 65% wysokości celu. Kieruje go na 53% tej wysokości. Jej wpływ na prędkość opadania jest ograniczony do 52% prędkości poziomej. Można ją wyłączyć w ustawieniach.

### Ostrzeżenie i pułap lotu

Portret aktualnego celu pojawia się około 5 sekund przed spotkaniem. Próg odległości wynosi od 110 do 350 m i zależy od prędkości. Wskaźnik odlicza odległość poziomą. Po pojawieniu się portret pozostaje widoczny również przy hamowaniu. Pokazuje aktualną siłę, wymaganą siłę i wysokość przeciwnika. Po przelocie nad celem znika po 1,55 s.

Za osiągnięcie wysokości 1 000 m po raz pierwszy gracz otrzymuje 50 PB. Do obliczeń służy najwyższy punkt lotu. Powrót z kosmosu nie odbiera nagrody. Wysokość jest niezależna od mnożnika dystansu w Akcie II.

### Cele Aktu I

Dzień w ostatniej kolumnie pochodzi z próby z samą spacją przy włączonej asyście.

| Cel | Odcinek | Dystans (m) | Wysokość (m) | Siła | Premia ($) | EXP | PB | Dzień w teście |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Pan Słoma | Farma i łąki | 400 | 10 | 80 | 75 | 25 | 5 | 5 |
| Don Śmigło | Wietrzne wzgórza | 720 | 12 | 120 | 150 | 50 | 10 | 9 |
| Dziad Borowy | Las | 1 100 | 22 | 160 | 350 | 100 | 15 | 13 |
| Kapitan Mewa | Wybrzeże | 1 850 | 40 | 220 | 1 000 | 200 | 25 | 17 |
| Kraken | Morze | 2 950 | 75 | 280 | 2 500 | 400 | 50 | 24 |
| Baron Głaz | Skaliste klify | 4 300 | 120 | 340 | 5 000 | 750 | 75 | 32 |
| Faraon Piachu | Pustynia | 5 800 | 350 | 400 | 15 000 | 1 500 | 150 | 38 |

Za Faraonem do oazy pozostaje 200 m. Jeśli kurczak rozbije ostatni cel i spadnie przed metą, kolejna próba ma już wolną trasę. W teście pokonał Faraona w dniu 38 i osiągnął metę dzień później.

### Uderzenia

**Siła uderzenia** wynosi `floor(prędkość pozioma w km/h × mnożnik ładunku × mnożnik siły + premia wybuchowa)`. Po pierwszym przebiciu przeszkody Petarda lub Beczka prochu traci premię do końca próby. Przykładowo przy 180 km/h Kowadło daje 315 siły. Kraken pada, ale na Barona Głaza zabraknie 25.

| Siła względem progu | Zachowana prędkość pozioma |
| --- | --- |
| Mniej niż 100% | Kraksa kończy lot |
| Od 100% do poniżej 125% | 40% |
| Od 125% do poniżej 150% | 65% |
| Od 150% do poniżej 200% | 85% |
| Co najmniej 200% | 100% |

## Co kupować w warsztacie

Każdy z czterech slotów mieści jedną część. Powrót do wcześniej kupionej części jest darmowy. Ceny oznaczają dolary z gry. Katalog liczy 60 pozycji, w tym cztery opcje startowe. Rampę i bak ulepsza się oddzielnie. Paliwo odnawia się bezpłatnie przed każdą próbą.

### Trzy paski ulepszeń

Koszt dotyczy przejścia o jeden poziom. Długość dodaje 7 km/h, wysokość daje 2,1 m wysokości startu i 0,95 s bazowego szybowania, paliwo dodaje 15% bazowej pojemności. Na poziomie zerowym start to 56 km/h z wysokości 3 m, przed uwzględnieniem części.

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

Bazowy czas szybowania służy do obliczenia tempa opadania. Faktyczna długość lotu zależy też od prędkości, kąta steru, dopalacza i zderzeń.

- Punkt wyjścia to **7,8 s**. Dodaj czas skrzydeł z tabeli i 0,95 s za każdy poziom wysokości rampy. Pomnóż sumę przez mnożnik siły nośnej i korektę ładunku. Parasolka dodatkowo mnoży wynik przez 1,15.
- Tabela pokazuje dodatek `1,24 × glide` zaokrąglony do 0,1 s. W obliczeniach gra używa pełnej wartości, a `glide` oznacza parametr skrzydeł z `Data.gd`.
- Początkowa prędkość pionowa w m/s wynosi `8,5 + 0,11 × glide + 0,14 × poziom wysokości rampy`. Wznoszenie po wybiciu stopniowo wygasa.
- Powyżej limitu prędkości skrzydeł rośnie opór. Prędkość pozioma w locie może osiągnąć najwyżej 116% limitu po premiach. Wznoszenie kosztuje prędkość, a nurkowanie pozwala ją odzyskać.
- Współczynnik wznoszenia wynosi 1,13 dla wirnika i 0,91 dla szybowca. Wirnik zmniejsza utratę prędkości poziomej związaną z podnoszeniem dzioba o 26%.
- Sygnał przeciągnięcia pojawia się po wychyleniu steru w górę o ponad 6° przy prędkości poziomej poniżej progu skrzydeł. Próg wynosi 8 m/s plus 0,24 m/s za każdą jednostkę `glide`, maksymalnie 21 m/s łącznie.

| Skrzydła | Cena ($) | Rodzaj | Dodatek do czasu (s) | Limit km/h |
| --- | --- | --- | --- | --- |
| Papier po maśle | 0 | szybowiec | 0,0 | 78 |
| Torba na chleb | 45 | szybowiec | 2,2 | 94 |
| Latawiec | 130 | szybowiec | 5,0 | 112 |
| Wiatraczek | 245 | wirnik | 7,4 | 102 |
| Parasol ogrodowy | 350 | szybowiec | 8,7 | 138 |
| Wiatrak z kuchni | 570 | wirnik | 12,4 | 128 |
| Obrus w kratę | 880 | szybowiec | 13,6 | 166 |
| Kacze lotki | 1 350 | szybowiec | 18,6 | 186 |
| Żyrokopter | 2 100 | wirnik | 24,8 | 167 |
| Skrzydło wydmowe | 3 000 | szybowiec | 26,0 | 209 |
| Żagiel z kutra | 4 100 | szybowiec | 31,0 | 217 |
| Śmigłowiec | 5 100 | wirnik | 38,4 | 195 |
| Albatros | 6 800 | szybowiec | 39,7 | 240 |
| Ważka | 8 700 | wirnik | 48,4 | 219 |
| Płaszczka | 10 600 | szybowiec | 49,6 | 265 |
| Helikopter ratunkowy | 13 400 | wirnik | 62,0 | 232 |
| Skrzydła bociana | 16 900 | szybowiec | 59,5 | 289 |
| Kondor polarny | 23 000 | szybowiec | 70,7 | 315 |

### Dopalacze

**Dozowany** ciągnie przy przytrzymanej spacji. **Ciągły** spala pozostałe paliwo po pierwszym uruchomieniu. **Impulsowy** wyzwala osobne ładunki co najmniej 0,22 s od siebie. Paliwo zwiększa czas lub liczbę strzałów, którą zaokrąglamy do najbliższej liczby całkowitej. Przyrosty dotyczą samego napędu przed uwzględnieniem kąta steru i oporu. Wychylenie dzioba w górę kieruje więcej ciągu na wznoszenie.

| Dopalacz | Cena ($) | Rodzaj | Przyrost km/h na sekundę lub impuls | Bazowy zapas |
| --- | --- | --- | --- | --- |
| Bez napędu | 0 | brak | 0 | 0 s |
| Gazowana oranżada | 65 | dozowany | 16 | 2,4 s |
| Korek od szampana | 150 | impuls | 19 | 3 impulsy |
| Rakieta z odpustu | 275 | ciągły | 27 | 3,8 s |
| Pompka rowerowa | 470 | dozowany | 20 | 4,6 s |
| Lemoniada XL | 740 | impuls | 29 | 4 impulsy |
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

Ciężar skraca bazowy czas szybowania. Faktyczna utrata dystansu zależy od prędkości i sterowania. Premia Dodatkowego zbiornika mnoży pojemność przez 1,35 po uwzględnieniu poziomu paliwa i premii postaci.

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

## Kontakt z ziemią i wodą

Gra sprawdza kolejno odbicie od wody, działanie Sprężyny z łóżka i warunki lądowania. Wszystkie prędkości w tym rozdziale są podane w m/s.

1. **Odbicie od wody** jest możliwe w Akcie I między 2 120 a 3 890 m, a w Akcie II na pierwszych 52% trasy bez bossa. Przed kontaktem z wodą trzeba użyć steru lub wyrównania. Prędkość pozioma musi wynosić co najmniej 25 m/s (90 km/h), a wychylenie steru musi być mniejsze niż 8° w obie strony. Prędkość opadania nie może przekraczać 20% prędkości poziomej. Przykładowo przy 25 m/s można opadać najwyżej 5 m/s. Kurczak zachowuje 85% prędkości poziomej i odbija się w górę z prędkością od 2,4 do 6 m/s. Możliwe są dwa takie odbicia w locie. Przed drugim trzeba ponownie użyć steru lub wyrównania.
2. **Sprężyna z łóżka** działa raz w próbie. Zachowuje 82% prędkości poziomej i odbija kurczaka z prędkością pionową od 4 do 10 m/s. Udane odbicie od wody nie zużywa sprężyny.
3. **Kraksa** następuje, jeśli przy kontakcie ster wskazuje ponad 25° w dół lub prędkość opadania przekracza jednocześnie 8 m/s i 43% prędkości poziomej. Przed przyziemieniem warto wyrównać ster klawiszem S.
4. **Łagodne lądowanie** przechodzi w ślizg. Kurczak wytraca prędkość do zatrzymania. Ślizg zwiększa dystans i czas rozliczanej próby. Cała próba po zjeździe z rampy trwa najwyżej około 180 s.

## Rozliczenie próby

| Składnik | Stawka przed premiami |
| --- | --- |
| Dystans przed przeliczeniem skali mapy | 0,32 $ za każdy metr pierwszego kilometra i 0,52 $ za każdy kolejny metr |
| Maksymalna wysokość | 1 $ za metr |
| Czas od wybicia do końca próby, razem ze ślizgiem | 1 $ za sekundę |
| Maksymalna prędkość pozioma | 0,14 $ za każdy km/h |

Za 1 500 m bazowego dystansu gracz dostaje 580 $ za samą odległość. Na tę kwotę składają się 320 $ za pierwszy kilometr i 260 $ za dalsze 500 m.

- Każdy składnik zaokrąglamy w dół, stosujemy mnożnik zarobków i ponownie zaokrąglamy w dół. Premie za przeszkody, zlecenia i zadania dodajemy osobno.
- EXP za próbę to część całkowita z sumy dystansu bazowego podzielonego przez 13 i czasu pomnożonego przez 0,8. Minimum to 3 EXP. Trafienia dają dodatkowy EXP.
- **Pierwszy lot bez sterowania** daje 124 m i 66 $. Wystarczy na wydłużenie rampy za 25 $ i Skrzynkę po jajach za 35 $ albo na Gazowaną oranżadę za 65 $.
- Przerwanie próby przed wynikiem pomija rozliczenie. Lokalny pojedynek nie zmienia kampanii. W LAN każdy zachowuje własne wyniki.

### Wyzwania i sklep bonusowy

Każde z 13 wyzwań wypłaca PB automatycznie jeden raz. Kolejne progi to pierwszy lot (5), 100 m (5), 150 km/h (10), 35 m wysokości (10), 30 sekund (15), 1 000 m (20), 2 200 m (25), 100 m wysokości (25), Faraon (40), oaza (50), polarny boss (50), 10 000 m w Akcie II (75) i lot w kosmos na 1 000 m wysokości (50). Kolejność zdobywania jest dowolna. Siedem celów kampanii daje dodatkowo 330 PB.

| Zakup | Cena w PB | Stała premia |
| --- | --- | --- |
| Smar do kół | 15 | +5% prędkości startu i limitu skrzydeł |
| Kieszonkowy bak | 30 | +15% paliwa |
| Druga para piór | 50 | +8% czasu szybowania |
| Stalowy dziób | 75 | +10% siły uderzenia |
| Złota grzęda | 100 | +20% zarobków za parametry lotu |

Pełny sklep kosztuje 270 PB. Każdy bonus można kupić raz. Szczegóły dalszej progresji zawiera [opis Aktu II i postaci](META.md).
