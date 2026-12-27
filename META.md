# Postać i wyprawy polarne

W kampanii można lecieć solo albo we dwójkę przez LAN na komputerach. Klawisz **F** wysyła partnerowi porcję paliwa. Każdy pilot zachowuje własny postęp. Ekwipunek jest lokalny, a wymiana przez Steam pozostaje w planie. Za akty i bazę odpowiada [Acts.gd](game/progression/Acts.gd), za badania [Research.gd](game/progression/Research.gd), a za kontrakty i kolekcję [Expeditions.gd](game/progression/Expeditions.gd).

## Od pierwszego lotu

Poziom postaci wynosi `1 + floor(√(EXP / 75))`. Pierwszy awans następuje przy 75 EXP, kolejny przy 300 EXP. Na początku gracz ma poziom 1 i zero punktów. Każdy awans daje jeden punkt do wydania w **Postaci**. Wolne punkty to liczba zdobytych poziomów ponad pierwszy, pomniejszona o już wydane punkty.

- Punkty można dodać do zapasu paliwa, prędkości, siły nośnej, siły uderzenia albo zarobków z lotu. Rozdziela się je po jednym lub po pięć. „Rozdaj od nowa” bezpłatnie zwraca wszystkie przydzielone punkty.
- Przy `p` punktach jedna cecha dostaje `0,24 × (√(1 + p / 20) − 1)` premii. Pierwszy punkt daje około 0,59%, dziesięć punktów daje 5,39%, a sto daje 34,79%.
- Premie punktów, reliktów i ulepszeń założonych przedmiotów sumują się w obrębie cechy. Kolumna „Łącznie” uwzględnia też bazę i moduły. Zakupy ze sklepu za PB działają tylko w Akcie I. Po powrocie na farmę znów obowiązują, również w starszych zapisach.
- Prędkość wpływa na wyjazd z rampy i limit skrzydeł. Siła nośna wpływa na czas szybowania. Premia zarobków obejmuje cztery składniki wyniku lotu. Wypłaty za trafienia i zadania mają stałą wartość.
- W lokalnym pojedynku moduł zwraca podstawowe mnożniki i biały kolor. Nie przyznaje skrzynek, serc ani postępu zadań.

## Skrzynki i kolekcja

W ramach jednego zapisu oba akty dzielą szafkę i dzienny licznik. Progi to **30, 60, 90, 120 i 180 minut** aktywnej gry. Licznik zeruje się o północy UTC. [DailyDrops.gd](game/progression/DailyDrops.gd) liczy czas od startu i ostatniego sterowania w locie, maksymalnie przez 12 sekund bez nowej akcji. W warsztacie liczą się odcinki pomiędzy kliknięciami oddalonymi o najwyżej 12 sekund. Pauza, nieaktywne okno, sklep, menu i lokalny pojedynek nie dają postępów. Gra przyznaje zamkniętą skrzynkę automatycznie, również w powietrzu.

| Skrzynka | Szansa za czas gry | 1 szt. | 5 szt. | 10 szt. |
| --- | ---: | ---: | ---: | ---: |
| Drewniana | 60% | 1,99 zł | 9,95 zł | 19,90 zł |
| Srebrna | 30% | 3,99 zł | 19,95 zł | 39,90 zł |
| Złota | 10% | 7,99 zł | 39,95 zł | 79,90 zł |

Ceny są przykładowe, a od wersji 39 ekran zakupów jest ukryty do czasu wprowadzenia płatności. Zakupy oraz poniższe nagrody dodatkowe nie zużywają pięciu dziennych miejsc.

- **Drewniana** za nowe wyzwanie lub rozliczenie zadania dziennego.
- **Srebrna** za medal, trafienie w cel na trasie, kontrakt lub pierwszy lot na co najmniej 1 km w tygodniu.
- **Złota** za udane polowanie na bossa, rekord dystansu przy wysokości co najmniej 1000 m lub potwierdzony udział w turnieju.
- **Sezonowa** w trakcie „Zimowej poczty” od 24 grudnia do 6 stycznia włącznie zastępuje cotygodniową srebrną za lot na 1 km. Tydzień zaczyna się w poniedziałek o północy UTC. Zachowaną skrzynkę można otworzyć później.

### Szanse na jedno otwarcie

Każde otwarcie bez klucza daje jeden relikt. Osobne losowanie daje dodatkowy strój w 1% otwarć. W zwykłych skrzynkach każdy stopień rzadkości ma siedem równie prawdopodobnych przedmiotów z różnych kolekcji. Szansę z tabeli dzielimy wtedy przez siedem. Sezonowa zawiera tylko kolekcję wydarzenia. Skrzynki zgromadzone w wersji 30 zachowują własne kolekcje i pierwotne szanse, takie jak w drewnianej. Strój nie zmienia osiągów. Spacja lub przycisk **Pomiń** skraca animację, wynik jest już zapisany.

| Rzadkość | Drewniana | Srebrna | Złota i sezonowa | Dodatkowy strój w każdej |
| --- | ---: | ---: | ---: | ---: |
| Pospolity | 50% | 30% | 15% | — |
| Niepospolity | 30% | 34% | 25% | — |
| Rzadki | 14% | 24% | 35% | 0,60% |
| Epicki | 5% | 10% | 20% | 0,30% |
| Legendarny | 0,90% | 1,80% | 4,50% | 0,09% |
| Mityczny | 0,10% | 0,20% | 0,50% | 0,01% |

Nagrody dodatkowe i ich zawartość są przypisane do profilu, podobnie jak dotychczasowe przedmioty bez informacji o pochodzeniu. Gra zużywa przypisane sztuki w pierwszej kolejności. Jeśli do pieca trafi choć jedna taka sztuka, wynik również będzie przypisany. Cały lokalny ekwipunek pozostaje poza obrotem Steam.

### Pięć miejsc i piec

Premie zapewnia do pięciu **różnych** założonych reliktów. Każdy ma stałą cechę. Część wpływa na parametry lotu, część nagradza konkretne wyczyny, np. obrót lub rekord. Relikty są wyłączone w oficjalnych turniejach. W lokalnym pojedynku obaj gracze nadal lecą bez premii profilu.

Klikaj przedmioty, żeby dodać do pieca 10 egzemplarzy jednej rzadkości. Możesz mieszać kolekcje i powtarzać ten sam relikt. Kliknięcie zajętego gniazda wyjmuje przedmiot. Piec chroni aktywną kopię i wyklucza relikty mityczne. Po potwierdzeniu zawsze zużywa 10 sztuk. Z szansą 50% dostaniesz jeden losowy relikt o stopień rzadszy spośród ośmiu kolekcji, w pozostałych 50% nie dostaniesz nic. Zamknięcie animacji nie cofa operacji.

Definicje przedmiotów, wagi losowania i migracja znajdują się w [Loot.gd](game/progression/Loot.gd). [Panel Steam i sklep](PLATFORMY.md) rozdzielają kolekcję lokalną od przyszłego handlu.

## Akt II i skala mapy

Po pokonaniu Faraona Piachu i dotarciu do oazy odblokujesz **Ekspedycje**. Tu wybierzesz trasę na Antarktydę albo pojedynek z morsem i sprawdzisz zadania dzienne oraz kontrakty.

Startujesz w oazie. Ocean Południowy zaczyna się na **900 m**, kry lodowe na **4 200 m**, fiordy na **9 000 m**, a lodowiec na **15 000 m**. Metą jest biegun na **24 000 m**. Mnożnik dystansu z poprzednich wersji nie obowiązuje. Po dotarciu do mety danego aktu możesz bić rekordy bez ponownego uruchamiania finału.

### Dwa warsztaty w jednym zapisie

W zakładce **Wyprawa** przełączysz się między farmą i przystanią, a w **Pilot → Baza** rozbudujesz bazę. Każda ma własne pieniądze, dzień, zakupione części, wybrany zestaw, poziomy ulepszeń, kąt rampy i wyniki. Poziom pilota, cechy, medale, wyzwania, kolekcja, punkty bonusowe i baza należą do profilu. Zmiana aktu zachowuje badania i postęp ekspedycji.

Przy pierwszym wczytaniu dawnego Aktu II wspólny warsztat trafia na farmę. Rekord z mnożnikiem zostaje w archiwum, a nowa wyprawa zaczyna się od zera. Gra zachowuje też poziomy ulepszeń sprzętu z dawnych wypraw. Działają w przystani po nabyciu odpowiedniej konstrukcji.

### Badania w przystani

W przystani kliknij wiersz sprzętu w sekcji **Drzewko rozwoju**, żeby otworzyć [drzewko konstrukcji](game/ui/ResearchTree.gd). Każda kolumna odpowiada jednemu tierowi. Strzałki prowadzą od wymaganego modelu do jego następców. Po kliknięciu modelu otworzy się [widok modułów](game/ui/ResearchPage.gd). Kliknij część, by porównać premie tej konstrukcji przed montażem i po nim. Tabela pomija premie z bazy i innych części zestawu. Kliknij kartę konstrukcji po lewej, żeby wrócić do jej aktualnych parametrów, zbadać model, kupić go lub założyć.

Pierwszy lot wykonasz na desce surfingowej z liściem palmowym. Syfon kokosowy i sieć muszelek znajdziesz w dwóch pozostałych kategoriach. Startowe mocowanie napędu i pusty hak również zdobywają PN. Jeśli model jest dostępny w obu aktach, w przystani kosztuje 130% ceny z farmy po zaokrągleniu do 5 $. Rozbieg, rampa i bak kosztują o 40% więcej. Dystans daje 0,32 $ za metr oraz dodatkowe 0,06 $ za każdy metr powyżej kilometra, przed premiami i zaokrągleniem.

1. Każda z czterech używanych konstrukcji osobno zdobywa punkty nauki. Liczba PN przed premią laboratorium to 6 plus 0,7 razy pierwiastek z dystansu w metrach. Pokonanie morsa dodaje 12 PN. Do wspólnej puli trafia dodatkowo około 18% wyniku jednej konstrukcji, co najmniej 1 PN.
2. Każdy model ma trzy gałęzie po trzy moduły. Wybierz następcę i sprawdź, która gałąź do niego prowadzi. Zbadaj jej moduły od lewej do prawej. Pozostałe ścieżki pozostają dostępne. Wcześniejsze badania i zamontowane części zachowują ważność.
3. Zbadany moduł możesz kupić za pieniądze, żeby uzyskać jego premię na tej konstrukcji. Do dalszych badań wystarczy sam projekt.
4. Wybierz kartę następcy po prawej. Nowy projekt zużywa PN poprzednika. Jeśli punktów zabraknie, gra uzupełni różnicę z wolnych PN. Przed potwierdzeniem zobaczysz koszt. Sprzęt Omega podlega tym samym zasadom co inne modele.

### Nowe gadżety w Akcie II

| Rodzaj | Gadżet | Działanie przed montażem modułów |
|---|---|---|
| Lot | Stateczniki | Opór −18% |
| Lot | Balon termiczny | Nośność +30%, prędkość −8% |
| Napęd | Wtrysk nitro | Ciąg dopalacza +28%, paliwo −12% |
| Napęd | Bak kriogeniczny | Paliwo +55%, opór +6% |
| Balast | Taran lodowy | Siła każdego uderzenia ×2,25, lot −12% |
| Jednorazowe | Harpun | +260 siły przy pierwszym trafieniu w locie, lot −6% |

Przycisk **Zdejmij** przywraca pusty zaczep. Jednorazowy ładunek wraca przed kolejnym lotem.

### Wspólna baza i prestiż

Pierwsza gwiazdka jest za oazę. Następne zdobędziesz w Akcie II. Każdy próg działa raz.

| Cel | Progi dające po jednej gwiazdce |
| --- | --- |
| Rekord w jednym locie | 250, 900, 2 400, 4 200, 9 000, 15 000, 24 000, 30 000 i 36 000 m |
| Zakupione moduły | 8, 24, 60, 120 i 200 |
| Polowania | Pierwsze zwycięstwo nad każdym z trzech morsów |

Za gwiazdkę ulepszysz budynek o jeden poziom. Każdy ma trzy poziomy. Katapulta daje +4% prędkości, tunel +5% nośności, rafineria +6% paliwa, kuźnia +8% siły, a poczta +7% zarobków za poziom. Te premie działają w obu aktach. Laboratorium zwiększa przyrost PN w przystani o 15% za poziom.

Po dotarciu do bieguna otrzymujesz pierwszy stopień prestiżu. Rekordy 30 i 36 km dają drugi i trzeci stopień. Każdy dodaje 5% do zarobków z lotów w obu aktach. Zachowujesz sprzęt i badania.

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

Morsy są osobnymi polowaniami. [Przeciwnicy na trasie do bieguna](BALANS.md#cele-aktu-ii) nie dają serc, a wybrany mors zastępuje ich na czas lotu.

Wybierz jednego morsa w Ekspedycjach. Pokonanie go kończy lot i daje jedno serce oraz premię z tabeli. Boss pozostaje wybrany do kolejnej próby. Przycisk **Zdejmij bossa** przywraca trasę na biegun.

| Boss | Odcinek | Od oazy | Wysokość | Próg siły | Premia | EXP |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Pan Wąs | Kry lodowe | 4 800 m | 620 m | 220 | 600 $ | 60 |
| Baron Kieł | Fiordy | 9 600 m | 600 m | 320 | 1 150 $ | 115 |
| Król Lodowca | Lodowiec | 15 600 m | 560 m | 450 | 2 000 $ | 200 |

### Ulepszanie wyposażenia

W Akcie II otwórz drzewko odpowiedniej części, kliknij założony model i wybierz **Ulepsz sprzęt**. Poziom jest zapisywany osobno dla każdego modelu i zostaje zachowany po jego odłożeniu. Pusty hak i brak napędu nie podlegają ulepszeniu.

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
