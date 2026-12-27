# Jeszcze dolecę! • audyt techniczny v36

Podstawą porównania jest [v35, a495c3b](https://github.com/pabloosss/learntofly/tree/a495c3b3cf4baa68714c31e564de77dfafc57ebb). Testy uruchomiłem w Godocie 4.8 Standard pod Linuksem, bez okna. Porównania obejmują oba akty. **Wynik końcowy to czysty import oraz 38 udanych uruchomień 29 skryptów testowych.**

## Co pokazał audyt v35

W wersji wyjściowej 14 z 29 uruchomień zakończyło się niepowodzeniem. W kilku próbach sam skrypt wydrukował komunikat o sukcesie mimo błędu silnika. Uruchamiający je program w Pythonie poprawnie zakwalifikował te próby jako nieudane.

| Obszar | Przyczyna | Decyzja |
| --- | --- | --- |
| HUD | Podpowiedzi szukały sterowania w rodzicu widoku, którym w testach bywało okno. | Przekazywać sterowanie wprost. Samodzielny widok ma ustawienia domyślne. |
| Kamera, lot i trafienia | Próbka szybowca używała wirnika. Pomiar steru pomijał prędkość opadania. Część testów odwoływała się do obrysów z v20 i starego układu trasy. | Zmierzyć v35 przed zmianami. Sprawdzać każdy cel oddzielnie i próbować obu kierunków lotu. |
| Tło | Test szukał usuniętej warstwy stacji. Przy powierzchni wody smuga pomijała korektę osi pilota. | Sprawdzać obecne stacje. Współrzędne smugi wyznaczać z tej samej osi co sylwetkę. |
| Katalog i nagrody | Testy zakładały stałą liczbę kart na stronie, Omegę na końcu grupy, pomijały ładownię po nagrodzie i próbowały kupować za PB w przystani. | Sprawdzać rzeczywiste grupy, ścieżki powrotu oraz blokadę bonusów farmy w Akcie II. |
| Zapisy | Po błędzie zapisu część operacji nadal zmieniała stan w pamięci. Zegar nagród zerował licznik przed potwierdzeniem zapisu. Zbyt duży plik mógł zastąpić poprawny zapis. | Cofnąć nieudane operacje, zachować czas do ponowienia i sprawdzić długość pliku przed rotacją kopii. |
| Sesja | Po przerwaniu lotu lub pojedynku znacznik udziału mógł pozostać aktywny. | Zamykać sesję dokładnie raz. Oddzielić rozliczenie od nawigacji i animacji. |

Już w v35 silnik wykonywał 144 kroki fizyki na sekundę. Odtworzenie na farmie dawało ten sam wynik dla pięciu częstotliwości obrazu. Zachowałem krok, interpolację oraz limit 12 kroków na klatkę. Przy długim zawieszeniu systemu limit nadal ogranicza nadrabianie czasu.

## Kolejność prac i sprawdzeń

1. **Pomiar wyjściowy.** Uruchomiłem dotychczasowe testy, odtworzyłem lot i zapisałem wyniki badań. Nowy test przeszedł przez wszystkie modele i trzy gałęzie rozwoju każdego z nich na v35. Poprawiłem scenariusz powrotu do sklepu PB i raport błędów po przekroczeniu czasu.
2. **Badania.** Oddzieliłem definicje, operacje i opisy kart. Powtórnie wykorzystywane są parametry modelu. Saldo, plany, montaż i własność są czytane z bieżącego zapisu. Sprawdziłem koszty, efekty i ścieżki odblokowania. W przystani usunąłem drugie tworzenie tych samych czterech kart.
3. **Nagrody i zapis.** Wydzieliłem katalog, wspólne progi czasu i walidację kolekcji. Piec korzysta z generatora nagród zamiast wspólnego generatora efektów. Przetestowałem migrację, przypisane sztuki, wyposażenie, błędne zapisy, historię ośmiu otwarć i dwukrotne pominięcie animacji.
4. **Przebieg gry.** Rozdzieliłem nawigację, sesję i naliczenie wyniku. Sprawdziłem anulowanie, pauzę, pojedynek, obydwa finały i powroty ze skrzynek. Symulacja pełnego dysku objęła m.in. oba finały, zmianę slotu, zakup, badanie, montaż, rozbudowę bazy, punkty postaci, kontrakt i wybór bossa.
5. **Lot i rysowanie.** Ujednoliciłem odległości, dobór widocznego celu i wyznaczanie krain. Wydzieliłem rysowanie sprzętu, ograniczyłem konwersje liczb i tworzenie geometrii. Układ 20 odłamków powstaje raz na trafienie. Po kolejnych zmianach uruchamiałem próby kamery, nieba, krajobrazu, lotu i zderzeń.
6. **Porządki i wydanie.** Przeniosłem pięć osieroconych plików UID do ich skryptów. Wszystkie 122 skrypty projektu Godot mają unikalne, zapisane w repozytorium identyfikatory. Przeprowadziłem import i testy z czystego drzewa Git. Potem sprawdziłem pakiet gry z ZIP i zgodność zapisów w obu kierunkach.

Po podziale liczba wierszy w `Main.gd` spadła z 866 do 649, a w `FlightView.gd` z 698 do 522. Usunąłem m.in. niewykorzystywane pole blokady karty, powtórne wyliczanie dostępności badań w przystani, osobne progi czasu w ekranach oraz kilka niezależnych sposobów wyboru tego samego celu. Po przejrzeniu definicji bez bezpośrednich wywołań zostawiłem wywoływaną przez Godota metodę `_notification` oraz opisane w [PLATFORMY.md](PLATFORMY.md) punkty integracji `attach` i `checkout_request`.

## Gdzie wprowadzać kolejne zmiany

| Obszar | Pliki w katalogu game | Odpowiedzialność |
| --- | --- | --- |
| Wejście i lot | [Main](game/Main.gd), [FlightControls](game/flight/FlightControls.gd), [FlightSession](game/flight/FlightSession.gd) | Uruchomienie lotu, wejście gracza, przebieg pojedynczej próby |
| Fizyka i kontakt | [FlightPhysics](game/physics/FlightPhysics.gd), [BossCollision](game/physics/BossCollision.gd) | Ruch w stałym kroku, przecięcie trajektorii z obrysem |
| Przeciwnicy | [Enemies](game/enemies/Enemies.gd), [EnemyRoster](game/enemies/EnemyRoster.gd), [Windmill](game/enemies/Windmill.gd) | Dane, kolejność celów, powroty i obracające się skrzydła młyna |
| Świat i kamera | [World](game/world/World.gd), [FlightRegion](game/world/FlightRegion.gd), [FlightCamera](game/view/camera/FlightCamera.gd), [FrameSampler](game/view/camera/FrameSampler.gd) | Metry trasy, krainy, projekcja i interpolacja |
| Obraz | [FlightView](game/view/FlightView.gd), [FlightGear](game/render/FlightGear.gd), [render](game/render/) | Kolejność warstw, sprzęt, krajobraz, niebo i efekty |
| Zakupy i badania | [Equipment](game/progression/Equipment.gd), [Technology](game/progression/Technology.gd), [Research](game/progression/Research.gd), [ResearchCards](game/ui/ResearchCards.gd) | Koszty, zależności, punkty, efekty oraz opisy dla gracza |
| Wynik i ekrany | [FlightSettlement](game/progression/FlightSettlement.gd), [ScreenRouter](game/ui/ScreenRouter.gd) | Jedno rozliczenie na start, nawigacja, historia i skróty ekranów |
| Ekwipunek | [LootCatalog](game/progression/LootCatalog.gd), [Loot](game/progression/Loot.gd), [DailyDrops](game/progression/DailyDrops.gd) | Tabele losowania, stan szafki i aktywny czas |
| Zapis | [SaveSlots](game/saves/SaveSlots.gd), [InventorySchema](game/saves/InventorySchema.gd), [Acts](game/progression/Acts.gd) | Weryfikacja danych, kopie zapasowe, przenoszenie pól warsztatu |

W obu aktach początek trasy to 0 m, w Akcie II jest nim przystań. Dodatnia wysokość jest skierowana w górę, ekranowa oś Y w dół. Pozycja tła wynika z położenia kamery i współczynnika paralaksy danej warstwy. Fizyka korzysta z metrów. Przeliczenia dawnych mnożników po 6000 m pozostają w module świata dla starszych danych i prób LAN. Obie kampanie korzystają ze skali 1.

## Kontrola zgodności

| Próba | Wynik |
| --- | --- |
| Wejście i fizyka | Po 1440 kroków w ciągu 10 s dla każdego aktu przy 30, 60, 120, 144 i 240 FPS. W każdym akcie 11 próbkowanych pól zgadza się w każdym kroku. Przebiegi zgodne z referencją v35. |
| Pozycja po 10 s | Farma 655,342 m i wysokość 24,380 m. Przystań 770,860 m i wysokość 96,191 m. Scenariusz polarny uwzględnia wybranego bossa, bazę i zamontowany moduł. |
| Zderzenia | 3806 kontroli w teście trafień. W osobnym porównaniu 10 000 prób dało w obu wersjach 5334 kontakty. Zgodne identyfikatory, miejsca, kąty, strony, chwile i punkty styku. |
| Kamera i otoczenie | 4769 kontroli projekcji, 87 881 kontroli ruchu tła, 96 387 kontroli spotkań. Próba wznoszenia przez 192 klatki bez cofnięcia. |
| Kampania i wyposażenie | Trzy warianty testu Aktu I przy ręcznym kroku 1/60 s zakończyły się po 27, 26 i 31 lotach. Osobne loty na 67 pozycjach farmy. Przejście przez 73 modele i 657 modułów w przystani. |
| Balans | 37 376 kombinacji efektów modułów oraz 219 opisów kart w trzech stanach postępu zgodnych z v35. Bez zmian katalogów cen i parametrów sprzętu. |
| Losowanie | Pełne przeliczenie po 10 000 numerów losów dla czterech tabel. Szansa dodatkowego stroju pozostała równa 1%. |
| Widok | W 54 stanach ekranów porównano 2843 wystąpienia elementów z pominięciem bieżącego licznika FPS. W siedmiu kadrach lotu zgodne wszystkie 5689 zarejestrowanych poleceń rysowania po ujednoliceniu zapisu liczb. Klatki obejmowały rampę, farmę, młyn, morze, kosmos, przystań i morsa. To porównanie poleceń i właściwości, bez odczytu pikseli GPU. |
| Pliki | Trzy testowe profile v35 z obu aktów po wczytaniu i zapisie w v36 pozostały identyczne bajt po bajcie. Pakiet v35 odczytał je ponownie. Dodatkowo v36 poprawnie odczytała starszy profil v20 po trzech lotach i zakupach. |
| LAN | Dwie instancje przez 127.0.0.1, dziewięć par mnożników i przekroczenie granicy oazy. Bez testu na dwóch fizycznych komputerach. |

## Czas przygotowania obrazu

Przy 144 FPS na klatkę przypada **6,94 ms**. Poniżej czas CPU samej metody `_draw()` w milisekundach. Wykonałem naprzemiennie trzy serie dla każdej wersji tym samym skryptem. Każda seria obejmuje 24 klatki rozgrzewki i 180 próbek na scenę. W tabeli są mediany z trzech wyników. P95 to czas, w którym zmieściło się 95% próbek w serii.

| Scena | v35 mediana | v36 mediana | v35 P95 | v36 P95 |
| --- | ---: | ---: | ---: | ---: |
| Rampa | 3,390 | 3,163 | 5,009 | 3,626 |
| Farma | 1,953 | 1,774 | 2,802 | 2,065 |
| Młyn | 1,920 | 1,837 | 2,538 | 2,107 |
| Morze | 1,592 | 1,544 | 1,908 | 2,016 |
| Pustynia | 1,445 | 1,489 | 1,885 | 1,943 |
| Przystań | 1,494 | 1,511 | 2,026 | 1,849 |
| Mors | 1,903 | 1,900 | 2,442 | 2,864 |

Największy spadek P95 wystąpił na rampie. Na morzu, pustyni i przy morsie P95 wzrósł. Przy morsie warto powtórzyć pomiar z właściwą kartą graficzną. Osobny test 10 000 prób kolizji dał medianę 295,532 ms w v35 i 262,824 ms w v36, czyli o 11,1% mniej. To koszt całej serii. Czasy zależą od obciążenia maszyny.

## Powtórzenie testów i zakres wydania

Z katalogu repozytorium, z Godotem 4.8 i Pythonem 3 w PATH, uruchom poniższe polecenia. Ostatnie sprawdza generatory modeli i wymaga Node.js.

```sh
python3 scripts/test.py --loopback --profile
node scripts/models/build.mjs --check
```

Skrypt tworzy katalog tymczasowy na dane gracza. Próba `replay` wykonuje po pięć przebiegów dla każdego aktu. Zestaw automatyczny obejmuje testy bieżącej wersji. Porównania między wydaniami, dodatkowy pomiar 10 000 kontaktów, przegląd poleceń rysowania i próby pakietów wykonano osobno.

Paczka Windows x64 zawiera nowy eksport gry i silnik z wydania v35. Sprawdziłem ZIP, sekcję PCK programu, identyczność osadzonych danych z eksportem i brak skryptów testowych w eksporcie. Pakiet wyjęty z EXE uruchomiłem pod Linuksem w Godocie 4.8. Przeszedł start, próby zapisów i dziewięć skryptów obejmujących m.in. sterowanie, lot, badania, łupy, zderzenia i LAN.

**Ograniczenia.** Natywnego EXE nie uruchamiałem na Windowsie. Pomiar nie obejmuje kosztu GPU, synchronizacji z monitorem, opóźnień sterownika ani całej klatki. Stabilne 144 FPS wymagają pomiaru na docelowym komputerze. Nie testowałem zewnętrznych usług Steam.
