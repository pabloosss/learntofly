# Jeszcze dolecę! • audyt i refaktoryzacja v21

Punktem odniesienia jest [wersja 20](https://github.com/pabloosss/learntofly/tree/5a8ffdd239e935e92bff29478b629eb47699f7ca) w Godocie 4.8. Sprawdziłem kod gry, import zasobów, ustawienia zegara, eksport Windows, przepływ zapisów, tryby rozgrywki, narzędzia do modeli i testy. Zachowałem ceny, nagrody, parametry lotu, kolejność sprzętu, pliki graficzne i ustawienia fizyki.

## Najważniejsze ustalenia

| Obszar | Stan w v20 | Zmiana w v21 |
| --- | --- | --- |
| Zegar | Godot wykonywał 144 kroki fizyki na sekundę. Część starszych testów ręcznie podawała 1/60 s. | Jeden zegar fizyki. Kamera interpoluje dwie próbki, zatrzymuje interpolację przy kontakcie, lądowaniu i zanurzeniu. |
| Kamera i teren | Osobne wzory dawały tę samą pozycję poziomą bossa i podłoża. Wysokość partnera i kierunek strzałki zależały od przybliżonej skali lokalnego gracza. | Wspólna projekcja odległości i wysokości, także przy nawrocie i po przekroczeniu oazy. |
| Kolizje | Jeden skrypt sprawdzał obrys, rozstrzygał kontakt i rysował efekty. Stałe okno ±16 m liczono w jednostkach licznika. | Fizyka odrzuca zbyt odległe cele w metrach trasy na podstawie wymiarów sylwetek. Efekty korzystają z zapisanego punktu trafienia. |
| Przeciwnicy | Menu i symulacja osobno obliczały wytrzymałość po poprzednim locie. | Wspólny wybór celu. Powracający przeciwnik pozostaje widoczny, bez ponownej wypłaty i utraty pędu. |
| LAN | Po oazie każdy gracz mógł mieć inny mnożnik. Kopie stanu współdzieliły zmienną pozycję partnera. | Pakiet przekazuje odległość fizyczną. Odbiorca przelicza ją według lokalnej mapy. Oba komputery powinny uruchamiać v21. |
| Zapisy i zakupy | Kontroler sceny odpowiadał za zapis, zakupy, wejście, dźwięk i menu. W niektórych polach sprawdzano tylko typ tablicy. | Osobny moduł plików sprawdza również zawartość tablic. Ceny i limity poziomów pochodzą ze wspólnego katalogu. |
| Renderowanie | Przy każdym odświeżeniu powstawały m.in. punkty portretów i podziałki przyrządów. | Ponowne wykorzystanie geometrii, grupowanie kresek, osobne definicje grafiki nieba i krajobrazu. |

Usunięte powtórzenia obejmują również obliczanie wytrzymałości aktualnego celu, zbędne kopie stanu, nieużywane parametry sprawdzania wody i ślizgu, nieużywane kolory, oddzielną funkcję do osi X bossa i podwójne odczytywanie katalogu przez generatory modeli.

## Kolejność zmian i testów

1. **Punkt odniesienia.** W wersji 20 przeszło 15 z 19 dotychczasowych zestawów. Dodatkowo sprawdziłem generator grafik bez opcji zapisu. Zachowałem przebieg lotu i utworzyłem testowy zapis po trzech lotach i zakupach.
2. **Współrzędne i LAN.** Sprawdziłem kamerę, ruch wszystkich planów, wybrzeża i kolizje. Dwie lokalne instancje połączone przez ENet potwierdziły pozycje obu graczy i przekazanie paliwa przez 127.0.0.1.
3. **Symulacja, widok i menu.** Po wydzieleniu każdego obszaru powtórzyłem jego testy, następnie testy połączonych modułów. Sprawdziłem osobno sterowanie, profile, zakupy, starcia, powracające cele, oazę i obydwa finały.
4. **Struktura plików.** Po przeniesieniu skryptów zaktualizowałem odwołania, generatory i instrukcje. Zweryfikowałem import z czystego drzewa Git oraz wszystkie zestawy testów.
5. **Wydanie Windows.** Wyeksportowałem dane gry dla Windows i osadziłem je w niezmienionym silniku x64 z wydania v20. Sprawdziłem integralność ZIP, położenie sekcji PCK, zgodność jej zawartości z eksportem i uruchomienie wyodrębnionego pakietu w Godocie 4.8 pod Linuksem.

### Skąd cztery niepowodzenia w v20

- **encounters** przestawiał postać bez wykonania lotu, zostawiając poprzedni cel na radarze. Teraz osobne próby sprawdzają cel powracający i bieżący.
- **sky** pomijał część tekstur i sprawdzał stare prędkości chmur w ograniczonym obszarze ekranu. Próba śledzi oba plany w aktualnym kadrze.
- **piloting** oczekiwał 96 punktów siły przy środku Pana Słomy. W v20 pierwszy kontakt następuje już w pobliżu 390 m z siłą 97. Test sprawdza również punkt styku i wektor prędkości.
- **modes** oczekiwał 62 punktów obrażeń. W tym samym locie na v20 przy ręcznym kroku 1/60 s kurczak trafiał z siłą 76. Dodatkowa próba dwóch uderzeń działa przy 144 Hz.

## Wyniki

| Próba | Wynik |
| --- | --- |
| Czysty import i testy | Import oraz 29 uruchomień z 25 skryptów, w tym profil CPU i pięć częstotliwości obrazu, bez błędów |
| Sterowanie i lot | 1 440 kroków w 10 s. Wszystkie 11 próbkowanych pól identyczne z v20 przy 30, 60, 120, 144 i 240 FPS. Po 10 s dystans 655,342 m i wysokość 24,515 m |
| Kampania | W odtwarzalnych wariantach testu z krokiem 1/60 s odpowiednio 27, 26 i 31 lotów w obu wersjach. Zgodność całego dziennika wypłat |
| Zderzenia | 2 921 kontroli. Osobne porównanie 2 000 przypadków dla dziesięciu bossów dało 1 193 trafienia i identyczne dane zdarzeń w obu wersjach |
| Ruch tła | 87 881 kontroli, 11 ustawień rampy, postoje i nawroty. Dodatkowo 4 757 kontroli projekcji i interpolacji |
| Menu | 22 ekrany w każdym akcie. Identyczne drzewa elementów z uwzględnieniem pozycji, rozmiarów, obrotów, tekstów, kolorów, fontów i ścieżek grafik |
| Rysowanie | 4 652 z 4 653 porównanych poleceń zgodne po rozłożeniu geometrii na osobne elementy. W kadrze nad trasą na wysokości 4 362 m zmienił się kąt strzałki o 0,102°. Pozostałe kadry obejmowały rampę, farmę, młyn i morze |
| Zapis | Po odczycie testowego pliku v20 i zapisie w v21 plik był identyczny bajt po bajcie. V20 otworzyła go ponownie. Osobno sprawdzono 3 sloty, starsze dane bez opcjonalnych pól i odtwarzanie kopii |
| Dane z paczki Windows | Start, wczytanie v20, pełny przebieg kampanii testowej, sterowanie, kolizje, LAN i odtworzenie lotu przy 144 FPS bez błędów |

### Czas pracy CPU

Przy 144 FPS na całą klatkę przypada około **6,94 ms**. Poniższe wyniki obejmują tylko przygotowanie poleceń rysowania w metodzie `_draw()` w trybie bez okna. Dla każdej sceny odrzuciłem 24 klatki rozgrzewki, zarejestrowałem 180 klatek i powtórzyłem pomiar trzykrotnie na przemian z v20. Tabela pokazuje mediany z trzech serii w milisekundach. Kolumna p95 wskazuje czas, w którym mieści się 95% próbek.

| Scena | v20 mediana | v21 mediana | v20 p95 | v21 p95 |
| --- | ---: | ---: | ---: | ---: |
| Rampa | 3,250 | 3,119 | 3,824 | 3,728 |
| Farma | 1,772 | 1,664 | 2,086 | 2,068 |
| Młyn | 1,794 | 1,703 | 2,207 | 2,171 |
| Morze | 1,499 | 1,358 | 2,075 | 1,735 |
| Pustynia | 1,358 | 1,235 | 2,094 | 1,555 |

W osobnym pomiarze mediany z dziewięciu serii po 2 000 sprawdzeń kolizji wyniosły **92,80 ms w v20 i 49,73 ms w v21**. Spadek o około 46% dotyczy kosztu tego zestawu obliczeń. W czasie gry wykonuje się znacznie mniej sprawdzeń w jednej klatce.

### Ograniczenia

Środowisko testowe działa pod Linuksem bez wyświetlacza. Porównanie obejmuje polecenia rysowania i układy kontrolek. Do sprawdzenia na komputerze gracza pozostają wynik pikselowy, wydajność GPU, VSync, pełny ekran, rzeczywiste 144 FPS i start samego EXE w Windows. Próba sieciowa używała dwóch graczy na jednym komputerze. Nie wykonywałem eksportu WWW ani testu na dwóch fizycznych komputerach.

## Gdzie wprowadzać kolejne zmiany

| Obszar | Pliki |
| --- | --- |
| Przebieg gry | [Main](game/Main.gd), [FlightSession](game/flight/FlightSession.gd), [FlightControls](game/flight/FlightControls.gd) |
| Siły, lot i podłoże | [FlightPhysics](game/physics/FlightPhysics.gd), [World](game/world/World.gd) |
| Kamera i klatki pośrednie | [FlightCamera](game/view/camera/FlightCamera.gd), [FrameSampler](game/view/camera/FrameSampler.gd) |
| Przeciwnicy | [Parametry](game/enemies/Enemies.gd), [wybór celów](game/enemies/EnemyRoster.gd), [wiatrak](game/enemies/Windmill.gd) |
| Trafienia | [Obrys i kontakt](game/physics/BossCollision.gd), [efekty](game/render/BossEffects.gd) |
| Widok | [FlightView](game/view/FlightView.gd), [warstwy świata](game/render/), [rysunki tła](game/render/art/) |
| Menu i przyrządy | [Strony](game/ui/), [HUD](game/ui/FlightHud.gd), [przyrządy](game/ui/FlightPanel.gd) |
| Zakupy i rozwój | [Katalog](game/progression/Catalog.gd), [zakupy](game/progression/Equipment.gd), [nagrody](game/progression/Progression.gd), [wyprawy](game/progression/Expeditions.gd) |
| Dane trwałe | [SaveSlots](game/saves/SaveSlots.gd) |
| LAN i dźwięk | [Team](game/net/Team.gd), [FlightPacket](game/net/FlightPacket.gd), [SoundEffects](game/audio/SoundEffects.gd) |

## Jak powtórzyć testy

W katalogu repozytorium z Godotem 4.8 i Pythonem 3 uruchom poniższe polecenia. Opcja `--loopback` otwiera próbny pokój na 127.0.0.1 na porcie UDP 38642. Testy działają na danych testowych. Node.js jest potrzebny tylko do sprawdzenia atlasów modeli.

```sh
python3 scripts/test.py --loopback --profile
node scripts/models/build.mjs --check
```

Skrypt [test.py](scripts/test.py) sprawdza import i wszystkie scenariusze z katalogu [tests](game/tests/). Porównuje też stan lotu w pięciu przebiegach [replay.gd](game/tests/replay.gd). [profile.gd](game/tests/profile.gd) drukuje czasy CPU. Liczby zależą od sprzętu i bieżącego obciążenia. Porównania między wersjami, w tym porównanie poleceń graficznych i pliku v20, wykonano dodatkowo poza tym zestawem.
