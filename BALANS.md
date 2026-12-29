# Balans lotu i katalog sprzętu

**Cel pierwszej wyprawy** to rozbicie siedmiu przeszkód i dotarcie do oazy na 6 000 m. W [trzech próbach v21](AUDYT.md) z krokiem 1/60 s zajęło to od 26 do 31 lotów. Test uwzględnia wypłaty za wyzwania. Gracz nie wydaje PB ani punktów postaci i leci bez reliktów oraz pomocy partnera.

Ceny i parametry części pochodzą z [Catalog.gd](game/progression/Catalog.gd). [FlightSession.gd](game/flight/FlightSession.gd) wywołuje [fizykę](game/physics/FlightPhysics.gd) co 1/144 s. [Progression.gd](game/progression/Progression.gd) prowadzi wyzwania, medale i sklep bonusowy. [Modes.gd](game/progression/Modes.gd) rozlicza dodatkowe tryby, a [Expeditions.gd](game/progression/Expeditions.gd) odpowiada za postać i polarną część gry.

## Gdzie celować

Trafienie wymaga kontaktu z obrysem przeciwnika na wysokości **co najwyżej** równej wartości w tabeli. Można nadlecieć z obu stron. Jeśli miniesz cel za wysoko, zawróć z dopalaczem albo spróbuj następnego dnia. Gra zalicza cele po kolei.

W kampanii pokonany przeciwnik może wrócić na trasę. Ponowne trafienie daje efekt wizualny i dźwiękowy bez kolejnej nagrody i utraty pędu. Słabsze uderzenie w aktualny cel Aktu I obniża jego wytrzymałość na kolejne loty. Przykładowo Kraken po trafieniu z siłą 250 ma już tylko 30 z 280 punktów. W trybie Seria wszystkie cele zaczynają każdą próbę z pełną wytrzymałością.

### Sterowanie i asysta

- **A, W, ← lub ↑** obracają maszynę w lewo, **D, → lub ↓** w prawo. Krótkie naciśnięcie koryguje kąt. Przytrzymanie pozwala robić kolejne obroty o **360°** nawet na Papierze po maśle. Licznik pojawia się pod wysokością.
- Po puszczeniu klawisza dziób utrzymuje ustawienie. Podczas szybkiego obrotu maszyna zachowuje rozpęd, po czym stopniowo zmienia tor lotu. **S** lub **prawy przycisk myszy** płynnie wyrównuje dziób w prawo i zeruje niedokończony obrót. Kolejna korekta przerywa wyrównanie.
- Przytrzymaj **lewy przycisk myszy** i wskazuj kierunek wokół pilota. Gdy przestajesz poruszać myszą, kąt pozostaje stały mimo ruchów kamery. Możesz celować także za siebie. **Spacja** uruchamia dopalacz w kierunku dzioba.
- Obrót zaczyna się w pierwszym kroku sterowania. Zależy od prędkości i rodzaju skrzydeł. Na papierze wpływ prędkości jest mały. Powyżej 70° papier składa się i łatwiej dokończyć obrót. Na latawcu kierunek szybowania nadrabia 10% różnicy względem poprzedniego kąta dzioba na każde 1/33 s. Silnik gry przelicza ten współczynnik na używany krok symulacji.
- W v10 po naciśnięciu S kierunek szybowania podąża za obracającym się dziobem. W jednym kroku przy 60 Hz korekta wynikająca z samego steru wynosi najwyżej 5°. Grawitacja, ciąg i zderzenia osobno wpływają na tor lotu. Po przeciągnięciu ustaw skrzydło poziomo albo lekko opuść dziób. Wysokość potrzebna do odzyskania sterowności zależy od prędkości. Zobacz [próby na papierze, latawcu i Orle](PROBA.md#sterowanie-w-v9-i-v10).
- Pełny obrót na początkowym sprzęcie zajmuje około 3,2 s. W [pomiarach](PROBA.md#porównanie-sterowania) oddzielamy obrót dzioba, zmianę kierunku szybowania oraz rzeczywisty ruch po uwzględnieniu opadania.
- **Asysta** pomaga obniżyć lot tylko na neutralnym sterze, po upływie 1,35 s od ostatniej ręcznej korekty. Działa przy locie w prawo, gdy do najbliższego celu pozostało mniej niż 5 s i kurczak jest powyżej 65% wysokości celu. Kieruje go na 53% tej wysokości. Można ją wyłączyć w ustawieniach.

### Znacznik przeciwnika i pułap lotu

Od wybicia aż do spotkania z przeciwnikiem jego portret przesuwa się u dołu ekranu. Pozostaje tam również po przelocie nad celem. Z daleka pokazuje położenie w skróconej skali, a na ostatnich metrach ustawia się dokładnie pod przeciwnikiem. Strzałka wskazuje kierunek także przy locie wstecz i wysoko nad ziemią. Liczba oznacza odległość poziomą.

Podstawowy zasięg rozwinięcia karty u góry ekranu w kolejności trasy to 400, 620, 890, 1 250, 1 800, 2 300 i 3 000 m. Gra wybiera największą z trzech wartości — podstawowy zasięg, drogę przewidywaną w 11 sekund i wysokość do wytracenia pomnożoną przez 1,65. W Akcie II zasięg to 80% dystansu do morsa od startu plus 300 m, maksymalnie 3 200 m przed uwzględnieniem prędkości i wysokości. Karta pozostaje widoczna po zwolnieniu i po nawrocie. Zielona obwódka oznacza wystarczającą siłę i odpowiednią wysokość. Wyrwa w pierścieniu odpowiada uszkodzeniom z poprzednich prób.

Za pierwszy lot na wysokość **4 000 m** przysługuje medal „Kogut w kosmosie” i 50 PB. Liczy się najwyższy punkt lotu. Mnożnik dystansu w Akcie II nie zmienia pułapu.

### Cele Aktu I

Dzień w ostatniej kolumnie pochodzi z testu v21 z samą spacją, włączoną asystą i krokiem 1/60 s.

| Cel | Odcinek | Dystans (m) | Wysokość (m) | Siła | Premia ($) | EXP | PB | Dzień w teście |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Pan Słoma | Farma i łąki | 400 | 40 | 80 | 75 | 25 | 5 | 5 |
| Don Śmigło | Wietrzne wzgórza | 720 | 48 | 120 | 150 | 50 | 10 | 9 |
| Dziad Borowy | Las | 1 100 | 88 | 160 | 350 | 100 | 15 | 13 |
| Kapitan Mewa | Wybrzeże | 1 850 | 160 | 220 | 1 000 | 200 | 25 | 16 |
| Kraken | Morze | 2 950 | 300 | 280 | 2 500 | 400 | 50 | 20 |
| Baron Głaz | Skaliste klify | 4 300 | 480 | 340 | 5 000 | 750 | 75 | 25 |
| Faraon Piachu | Pustynia | 5 800 | 1 400 | 400 | 15 000 | 1 500 | 150 | 27 |

Za Faraonem do oazy pozostaje 200 m. W próbie z samą spacją gracz osłabił Faraona w dniu 26, a w dniu 27 przebił się przez niego i dotarł do mety. Po rozbiciu ostatniego celu droga do oazy pozostaje wolna nawet w razie wcześniejszego lądowania.

### Cele Aktu II

Zasady kolejności, śladów po ciosach i zachowanej prędkości są wspólne z Aktem I. Dystans liczy się od oazy. Ostatnia kolumna to dzień z symulacji czystej przystani w wersji 40: bot trzyma samą spację, ma włączoną asystę i kupuje pierwsze dostępne badanie, część lub ulepszenie.

| Cel | Odcinek | Dystans (m) | Wysokość (m) | Siła | Premia ($) | EXP | PB | Dzień w symulacji |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Zamek z piasku | Plaża | 500 | 120 | 110 | 250 | 40 | 10 | 5 |
| Wrak statku | Ocean | 1 900 | 180 | 200 | 900 | 120 | 15 | 23 |
| Platforma wiertnicza | Ocean | 3 200 | 260 | 320 | 2 200 | 250 | 20 | 33 |
| Góra lodowa | Kry lodowe | 6 800 | 360 | 480 | 5 000 | 500 | 30 | 56 |
| Stacja polarna | Fiordy | 12 200 | 520 | 650 | 10 000 | 1 000 | 40 | 66 |
| Lodowa twierdza | Lodowiec | 21 000 | 1 400 | 900 | 25 000 | 2 500 | 100 | 87 |

Bot dociera do bieguna w dniu 87. Bez przeciwników na trasie i ich premii ten sam bot potrzebuje 99 dni. Gracz, który sam wybiera zakupy i steruje, uzyska inny wynik.

### Trasa Aktu II

Po pokonaniu Faraona i dotarciu do oazy animacja pokazuje przylot do ciepłych krajów. W Akcie II każdy lot zaczyna się na tej samej rampie na farmie. Trasa prowadzi przez krainy Aktu I, w tym pustynię i oazę. Pokonani przeciwnicy pozostają poza trasą. Oaza jest teraz punktem przelotu.

| Punkt trasy | Od farmy przy ×1 | Na mapie przy ×2 |
| --- | --- | --- |
| Oaza | 6 000 m | 6 000 m |
| Początek Oceanu Południowego | 6 300 m | 6 600 m |
| Lodowy brzeg | 7 100 m | 8 200 m |

Celem wyprawy na Antarktydę jest **5 000 000 m na mapie w jednym locie**. Każdy lot Aktu II bez bossa na co najmniej 3 000 m zwiększa skalę następnej wyprawy o 0,1. Mnożnik obejmuje wyłącznie odcinek za oazą. Prędkość lotu, wysokość i wypłata za dystans zależą od fizyki lotu i sprzętu.

Po wybraniu [polarnego bossa](META.md#bossowie-i-serca) obowiązuje stała skala ×1. Pan Wąs czeka na 7 250 m, Baron Kieł na 8 650 m, a Król Lodowca na 10 100 m. Pokonanie wybranego morsa kończy wyprawę.

### Uderzenia

**Siła uderzenia** wynosi `floor(prędkość w km/h × mnożnik ładunku × mnożnik siły + premia wybuchowa)`. Liczy się pełna prędkość, łącznie z ruchem pionowym. Po pierwszym przebiciu przeszkody Petarda lub Beczka prochu traci premię do końca próby. Przykładowo przy 180 km/h Kowadło daje 315 siły. To wystarczy na Krakena, a nieuszkodzonemu Baronowi Głazowi zostanie 25 punktów.

| Siła względem progu | Zachowana prędkość pozioma |
| --- | --- |
| Mniej niż 100% | Kraksa kończy lot |
| Od 100% do poniżej 125% | 40% |
| Od 125% do poniżej 150% | 65% |
| Od 150% do poniżej 200% | 85% |
| Co najmniej 200% | 100% |

## Co kupować w warsztacie

Każdy z czterech slotów mieści jedną część. Powrót do wcześniej kupionej części jest darmowy. Ceny oznaczają dolary z gry. Katalog liczy **64 pozycje** wraz z czterema opcjami startowymi. Ostatnia część w każdej kategorii wymaga Katalogu Omega za 150 PB. Samą część kupuje się potem za dolary. Rampę i bak ulepsza się oddzielnie. Paliwo odnawia się bezpłatnie przed każdą próbą.

### Trzy paski ulepszeń

Koszt dotyczy przejścia o jeden poziom. Długość dodaje 7 km/h na starcie i 1,4 km/h do limitu skrzydeł. Wysokość daje 5,5 m wysokości startu i nie zmienia tempa opadania. Paliwo dodaje 15% bazowej pojemności. Na poziomie zerowym start to 56 km/h z wysokości 9 m, przed uwzględnieniem części.

| Poziom | Długość ($) | Dodatek km/h | Wysokość ($) | Wybicie (m) | Paliwo ($) | Pojemność |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 25 | 7 | 30 | 14,5 | 50 | 115% |
| 2 | 60 | 14 | 70 | 20 | 95 | 130% |
| 3 | 130 | 21 | 145 | 25,5 | 170 | 145% |
| 4 | 280 | 28 | 290 | 31 | 325 | 160% |
| 5 | 560 | 35 | 600 | 36,5 | 720 | 175% |
| 6 | 1 000 | 42 | 1 150 | 42 | 1 350 | 190% |
| 7 | 1 750 | 49 | 2 100 | 47,5 | 2 300 | 205% |
| 8 | 2 800 | 56 | 3 600 | 53 | 3 900 | 220% |
| 9 | 4 700 | 63 | 5 900 | 58,5 | 6 400 | 235% |
| 10 | 7 600 | 70 | 9 100 | 64 | 9 900 | 250% |
| Suma | 18 905 | — | 22 985 | — | 25 210 | — |

### Pojazdy

Rozbieg trwa 2,15 s. Aktywne pojazdy nagradzają naciśnięcie **E** od 68% rozbiegu do krawędzi rampy. Poza tym oknem zostaje zwykła prędkość pojazdu. Przy standardowej rampie oba dodatki sumują się z podstawą i premią za długość. Całość zwiększa cecha prędkości. Limit prędkości skrzydeł rośnie o 20% wartości z kolumny Start, także przy pasywnych pojazdach. Premia za E działa tylko na starcie. Przy zmianie kąta rampy część rozpędu przechodzi w ruch pionowy.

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
| Bolid z beczki | 2 950 | aktywny | 52 | 15 |
| Ciągnik bez kabiny | 3 700 | aktywny | 49 | 32 |
| Wagonik z kopalni | 5 900 | pasywny | 69 | 0 |
| Ciuchcia z czajnika | 7 600 | pasywny | 77 | 0 |
| Kurnik GT | 9 700 | aktywny | 65 | 41 |
| Kombajn odrzutowy | 12 300 | aktywny | 74 | 46 |
| Bocian Express | 15 200 | pasywny | 88 | 0 |
| Omega • Proca | 19 600 | aktywny | 88 | 54 |

### Skrzydła

Bazowy czas szybowania służy do obliczenia tempa opadania. Faktyczna długość lotu zależy też od prędkości, kąta steru, dopalacza i zderzeń.

- Punkt wyjścia to **7,8 s**. Dodaj czas skrzydeł z tabeli oraz `4,75 × min(1, glide / 12)`, czyli wyważenie skrzydeł dla rampy na 5. poziomie. Rzeczywisty poziom rampy nie zmienia opadania. Pomnóż sumę przez mnożnik siły nośnej i korektę ładunku. Parasolka dodatkowo mnoży wynik przez 1,15.
- Tabela pokazuje dodatek `1,24 × glide` zaokrąglony do 0,1 s. W obliczeniach gra używa pełnej wartości, a `glide` oznacza parametr skrzydeł z `Catalog.gd`.
- Przy standardowym kącie rampy początkowa prędkość pionowa w m/s wynosi `3,18 + 0,052 × glide + 0,06 × poziom wysokości rampy`. Wznoszenie po wybiciu stopniowo wygasa.
- **Czerwone pole prędkościomierza** zaczyna się przy limicie założonych skrzydeł powiększonym o 20% prędkości z pojazdu i rozbiegu. Możesz go przekroczyć, ale opór szybko rośnie. Nurkowanie pozwala odzyskać prędkość. Po wytraceniu rozpędu słabnie siła nośna i pojawia się ostrzeżenie o przeciągnięciu.
- **Wirnik** startuje automatycznie. Czas pełnej mocy z [tabeli wirników](SPRZET.md#wirniki-w-wersji-26) mnożymy przez premie paliwa i siły nośnej oraz korektę ładunku. Parasolka wydłuża ten czas o 15%. Wysokość rampy wpływa na wybicie, a bak zasila osobny dopalacz. Wygaszanie trwa od 0,76 do 1,82 s zależnie od modelu. Potem łopaty kręcą się same i kurczak opada z [prędkością modelu](SPRZET.md#wirniki-w-wersji-41).

| Skrzydła | Cena ($) | Rodzaj | Dodatek do czasu (s) | Limit km/h |
| --- | --- | --- | --- | --- |
| Papier po maśle | 0 | szybowiec | 0,0 | 78 |
| Torba na chleb | 45 | szybowiec | 2,2 | 94 |
| Latawiec | 130 | szybowiec | 5,0 | 112 |
| Parasol ogrodowy | 350 | szybowiec | 8,7 | 138 |
| Obrus w kratę | 880 | szybowiec | 13,6 | 166 |
| Kacze lotki | 1 350 | szybowiec | 18,6 | 186 |
| Skrzydło wydmowe | 3 000 | szybowiec | 26,0 | 209 |
| Żagiel z kutra | 4 100 | szybowiec | 31,0 | 217 |
| Albatros | 6 800 | szybowiec | 39,7 | 240 |
| Płaszczka | 10 600 | szybowiec | 49,6 | 265 |
| Skrzydła bociana | 16 900 | szybowiec | 59,5 | 289 |
| Kondor polarny | 23 000 | szybowiec | 70,7 | 315 |
| Omega • Orzeł | 28 500 | szybowiec | 83,1 | 365 |

| Wirnik | Cena ($) | Czas pełnej mocy (s) | Limit km/h |
| --- | ---: | ---: | ---: |
| Wiatraczek | 245 | 8,3 | 102 |
| Wiatrak z kuchni | 570 | 16,7 | 128 |
| Żyrokopter | 2 100 | 25,8 | 167 |
| Śmigłowiec | 5 100 | 34,8 | 195 |
| Ważka | 8 700 | 41,7 | 219 |
| Helikopter ratunkowy | 13 400 | 48,5 | 232 |

### Dopalacze

**Rakiety i inne napędy dozowane** dają ciąg tylko podczas trzymania spacji. Po puszczeniu klawisza silnik przestaje zużywać paliwo. Jedynie **Fajerwerki z młyna** po zapłonie spalają cały zapas. **Impulsowy** wyzwala osobne ładunki co najmniej 0,22 s od siebie. Paliwo zwiększa czas lub liczbę strzałów, którą zaokrąglamy do najbliższej liczby całkowitej. Przyrosty dotyczą samego napędu przed uwzględnieniem kąta steru i oporu. Wychylenie dzioba w górę kieruje więcej ciągu na wznoszenie.

| Dopalacz | Cena ($) | Rodzaj | Przyrost km/h na sekundę lub impuls | Bazowy zapas |
| --- | --- | --- | --- | --- |
| Bez napędu | 0 | brak | 0 | 0 s |
| Gazowana oranżada | 65 | dozowany | 16 | 2,4 s |
| Korek od szampana | 150 | impuls | 19 | 3 impulsy |
| Rakieta z odpustu | 275 | dozowany | 27 | 3,8 s |
| Pompka rowerowa | 470 | dozowany | 20 | 4,6 s |
| Lemoniada XL | 740 | impuls | 29 | 4 impulsy |
| Fajerwerki z młyna | 1 120 | fajerwerki | 31 | 5,4 s |
| Dmuchawa do liści | 1 600 | dozowany | 23 | 6,6 s |
| Papryka chilli | 2 300 | impuls | 35 | 5 impulsów |
| Kometa z szopy | 3 200 | dozowany | 37 | 7,5 s |
| Turbina z suszarki | 4 300 | dozowany | 25 | 8,5 s |
| Wyrzutnia kolb | 5 900 | impuls | 39 | 6 impulsów |
| Rakieta na miód | 7 400 | dozowany | 44 | 10 s |
| Odrzutowy piecyk | 9 200 | dozowany | 31 | 12 s |
| Pióropusz | 11 500 | impuls | 46 | 7 impulsów |
| Rakieta słoneczna | 14 500 | dozowany | 55 | 14 s |
| Silnik odrzutowy | 18 200 | dozowany | 39 | 16 s |
| Pulsar | 22 600 | impuls | 57 | 9 impulsów |
| Omega • Plazma | 26 300 | dozowany | 52 | 18 s |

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
| Omega • Kometa | 22 200 | 3 | −20% | — |

## Kontakt z ziemią i wodą

1. **Kaczki na wodzie** można robić w obu aktach nad morzem między 2 120 a 3 890 m. W Akcie II można też odbić się od Oceanu Południowego między 6 300 a 7 100 m przed przeliczeniem skali, również w locie z bossem. Potrzebujesz co najmniej 18 m/s prędkości poziomej, kąta zejścia do 17° i dzioba odchylonego od poziomu maksymalnie o 18°. Możesz odbić się trzy razy w locie. Każde odbicie zachowuje 85% prędkości poziomej.
2. **Sprężyna z łóżka** działa raz w próbie. Zachowuje 82% prędkości poziomej i odbija kurczaka z prędkością pionową od 4 do 12 m/s. Udana kaczka nie zużywa sprężyny.
3. **Nurkowanie** następuje po wejściu do wody bez odbicia. Największa głębokość z lotu liczy się do wyzwań i medali. Dopalacz gaśnie. Próba kończy się po wypłynięciu lub po około 3,5 s pod wodą.
4. **Na lądzie** kąt zejścia powyżej 36° lub odchylenie dzioba od poziomu o ponad 38° kończy się kraksą. Przy łagodnym lądowaniu kurczak przechodzi w ślizg. Jeśli ma jeszcze rozpęd w prawo, naciśnij A lub wskaż myszą kierunek w górę, aby znów wystartować.
5. Ślizg i zanurzenie wliczają się do czasu rozliczanej próby. Wyzwania mierzą wyłącznie czas w powietrzu. Od wybicia do zakończenia próby może upłynąć najwyżej około 180 s.

## Rozliczenie próby

| Składnik | Stawka przed premiami |
| --- | --- |
| Dystans przed przeliczeniem skali mapy | 0,32 $ za każdy metr pierwszego kilometra i 0,52 $ za każdy kolejny metr |
| Maksymalna wysokość | 1 $ za metr |
| Czas od wybicia do końca próby, razem ze ślizgiem | 1 $ za sekundę |
| Maksymalna prędkość | 0,14 $ za każdy km/h |

Za 1 500 m bazowego dystansu gracz dostaje 580 $ za samą odległość. Na tę kwotę składają się 320 $ za pierwszy kilometr i 260 $ za dalsze 500 m.

- Każdy składnik zaokrąglamy w dół, stosujemy mnożnik zarobków i ponownie zaokrąglamy w dół. Premie za przeszkody, zlecenia i zadania dodajemy osobno.
- EXP za próbę to część całkowita z sumy dystansu bazowego podzielonego przez 13 i czasu pomnożonego przez 0,8. Minimum to 3 EXP. Trafienia dają dodatkowy EXP.
- **Pierwszy lot bez sterowania** daje 110 m i 81 $. Z tego 61 $ przypada na parametry lotu, a 20 $ na dwa wyzwania. Dwa medale dają razem 10 PB. Po pierwszym locie możesz wydłużyć rampę za 25 $, po drugim kupić Gazowaną oranżadę za 65 $.
- Przerwanie próby przed wynikiem pomija rozliczenie.

## Tryby gry

| Tryb | Cel i zasady wypłat |
| --- | --- |
| Kampania | W Akcie I pokonaj siedem celów i doleć do oazy. W Akcie II wystartuj z farmy, miń oazę i leć na Antarktydę albo na spotkanie z wybranym morsem. |
| Seria | Na sprzęcie z kampanii rozbij jak najwięcej z siedmiu celów w jednym locie. Postęp trasy i uszkodzenia z kampanii pozostają bez zmian. Nagrody pochodzą tylko z nowych wyzwań i medali. |
| Klasyczny | Przeleć 6 km bez przeszkód. Zacznij od podstawowego zestawu i 0 $. Zarobki powiększają osobny budżet. Działają bonusy za PB. Pierwsze ukończenie daje 50 PB i 25 PB za medal. |
| Arcade | Wybierz 1 000, 5 000 lub 25 000 $. Punkty za dystans, wysokość, prędkość i czas mają mnożniki odpowiednio 2,6, 2,2 i 1,75 zależnie od budżetu. Każde kolejne 150 punktów rekordu w danym budżecie daje 1 PB. |
| Pojedynek | Dwa loty na tym samym sprzęcie, na zmianę przy jednym komputerze. Wygrywa dystans. Zapis kampanii pozostaje bez zmian. |
| LAN | W wersji komputerowej dwaj gracze lecą jednocześnie i mogą przekazywać sobie paliwo. Każdy zachowuje własne wyniki. |

W Klasycznym i Arcade wymiana części zwraca ich pełną cenę. Sprzęt tych trybów jest oddzielony od kampanii. Wspólna gablota uwzględnia medale za wygranie Klasycznego, sumę rekordów Arcade i łączną liczbę PB.

## 35 wyzwań za gotówkę

Każdy próg wypłaca nagrodę raz. Łącznie można zdobyć **5 650 $**. Progi i wypłaty w każdym wierszu odpowiadają sobie po kolei. Rozbiórka liczy postęp kampanii, a pozostałe kategorie wymagają wyniku w jednym locie.

| Kategoria | Kolejne progi | Wypłaty ($) |
| --- | --- | --- |
| Dystans (m) | 100, 350, 1 000, 2 000, 4 000 | 10, 25, 60, 150, 350 |
| Wysokość (m) | 10, 35, 100, 200, 400 | 10, 25, 60, 150, 350 |
| Prędkość (km/h) | 60, 100, 150, 240, 350 | 10, 25, 60, 150, 350 |
| Czas lotu (s) | 10, 25, 40, 60, 90 | 10, 25, 60, 150, 350 |
| Rozbiórka | 1, 2, 3, 5, 7 pokonanych celów | 25, 60, 150, 350, 600 |
| Seria | 2, 3, 4, 5 trafień w jednym locie | 60, 150, 350, 600 |
| Kaczki | 1, 2 odbicia od wody | 25, 150 |
| Wstecz (m) | 15, 150 | 25, 350 |
| Nurkowanie (m) | 2, 10 | 25, 350 |

## 50 medali za punkty bonusowe

Komplet medali daje **1 525 PB**. Siedem celów Aktu I daje dodatkowo 330 PB. Gra pamięta zdobyte medale, więc ponowne spełnienie warunku nie wypłaca nagrody drugi raz.

| Co sprawdza gablota | Progi | Nagrody (PB) |
| --- | --- | --- |
| Ukończone loty | 1, 10, 25, 75 | 5, 10, 20, 35 |
| Dystans w jednym locie (m) | 100, 1 000, 2 200 | 5, 20, 25 |
| Pułap (m) | 35, 100, 4 000 | 10, 25, 50 |
| Prędkość i czas w powietrzu | 150 km/h, 30 s | 10, 15 |
| Akt I | 7 celów, oaza | 40, 50 |
| Akt II | Pokonany boss, 10 km w locie, Antarktyda | 50, 75, 100 |
| Klasyczny i Arcade | Oaza w Klasycznym, suma trzech rekordów 12 500 pkt | 25, 25 |
| Łączny dystans (m) | 500, 5 000, 50 000, 150 000 | 10, 15, 35, 50 |
| Łączny czas w powietrzu (s) | 60, 300, 1 500, 3 600 | 10, 20, 35, 60 |
| Rozbite cele łącznie, także w Serii | 1, 10, 25 | 10, 20, 35 |
| Odbicia od wody łącznie | 10 | 40 |
| Rozbite cele w jednym locie | 5 | 60 |
| Ukończone wyzwania | 18, 35 | 25, 100 |
| Zdobyte PB, w tym wydane | 250, 750 | 15, 35 |
| Saldo po locie ($) | 5 000, 25 000 | 20, 40 |
| Kolejne loty bez uderzenia w cel | 10, 25 | 15, 35 |
| Łączny dystans w lewo (m) | 25, 500 | 15, 40 |
| Suma najgłębszych zanurzeń z każdego lotu (m) | 10, 100 | 15, 40 |
| Pełne obroty łącznie | 1, 25 | 10, 40 |
| Lot do góry nogami | 2 s bez przerwy | 30 |
| Dystans bez użycia dopalacza | 1 000 m | 35 |
| Udane wybicie klawiszem E | 1 | 10 |
| Ukryty medal | Odkryj sekret w gablocie | 10 |

## 12 zakupów w sklepie bonusowym

Pierwszych osiem bonusów ma trzy poziomy za **10, 35 i 85 PB**. Pełne ulepszenie jednego kosztuje 130 PB. Pozostałe cztery kupuje się raz. Cały sklep kosztuje **1 250 PB**. Zakupy z wcześniejszych zapisów zachowują swoje działanie.

| Zakup | Koszt (PB) | Efekt |
| --- | --- | --- |
| Kalendarz | 10 / 35 / 85 | Obniża wyświetlany numer dnia o 1 za poziom. Licznik ukończonych lotów pozostaje bez zmian. |
| Księga zysków | 10 / 35 / 85 | +5% za parametry lotu na poziom, do +15% |
| Pióro feniksa | 10 / 35 / 85 | −10% podstawowego oporu na poziom, do −30% |
| Turbina | 10 / 35 / 85 | +5% ciągu na poziom, do +15% |
| Słaby punkt | 10 / 35 / 85 | +15% siły uderzenia na poziom, do +45% |
| Pasta poślizgowa | 10 / 35 / 85 | −10% dodatkowego oporu w czerwonym polu na poziom, do −30% |
| Antygrawitacja | 10 / 35 / 85 | Osłabia grawitację o około 3,33% na poziom, do −10% |
| Bak na zapas | 10 / 35 / 85 | +5% paliwa na poziom, do +15% |
| Kąt rampy | 30 | Regulacja od −10° do +30° co 1° |
| Katalog Omega | 150 | Dostęp do Procy, Orła, Plazmy i Komety w warsztacie |
| Kaseta VHS | 5 | Ponowne odtwarzanie odkrytych scen |
| Wariometr | 25 | Prędkość pionowa i opór powietrza na ekranie lotu |

Dalszy rozwój postaci opisano w [przewodniku po Akcie II](META.md).
