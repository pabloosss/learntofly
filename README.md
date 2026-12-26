# Jeszcze dolecę!

Kurczak został na farmie, a bociany poleciały do ciepłych krajów. Pierwszą maszynę robi z deski i papieru po maśle. Kolejnych części starczy mu aż na Antarktydę.

**Gra 2D na komputer • Godot 4.8 • język polski • solo, pojedynek i LAN**

![Kurczak rusza w stronę bocianów](game/art/running.png)

## Pierwszy lot

Otwórz warsztat, wybierz **Lecimy!** i obejrzyj plan. Po wybiciu krótko naciśnij **A** i puść. Na pierwszych skrzydłach wystarczy około 5°. Przy zbyt dużym kącie kurczak wytraci prędkość. **S** ustawia dziób poziomo. Odłóż pieniądze na długość rampy, oranżadę i pierwsze skrzydła. Startowy papier ogranicza kąt do zakresu od −7° do +12°. Kupione skrzydła pozwalają na ostrzejsze manewry. Po osiągnięciu 290 m w planie zobaczysz, kto czeka na 400. metrze. Musisz przelecieć na wysokości do 10 m z siłą co najmniej 80.

| Sterowanie | Działanie |
| --- | --- |
| Mysz | Zakupy, wyposażanie, ulepszanie i wybór trybu |
| Spacja lub Enter | Dalej, plan lotu, start, powrót z wyników |
| A / strzałka w lewo | Unieś dziób kosztem prędkości |
| D / strzałka w prawo | Zanurkuj, żeby nabrać prędkości lub trafić w cel |
| S lub prawy przycisk myszy | Wyrównaj lot |
| Lewy przycisk myszy w locie | Przytrzymaj i wskaż kierunek przed dziobem. Puść, aby zachować kąt |
| Spacja w locie | Uruchom dopalacz. Impulsy wymagają oddzielnych naciśnięć |
| E | Wybij się na zielonym polu aktywnego pojazdu |
| F | Wyślij paliwo partnerowi w LAN |
| Esc | Wróć lub wstrzymaj lot. W LAN czas płynie dalej |
| F11 | Przełącz pełny ekran w wersji komputerowej |

## Jak trafić w cel i dolecieć do kosmosu

Przed przeszkodą zobaczysz okrągły portret i odliczanie metrów do przeciwnika. Żółty łuk wydłuża się w miarę zbliżania. Gdy siła i wysokość są odpowiednie, obwódka zmienia kolor na zielony. Przy czerwonej strzałce w dół zanurkuj klawiszem **D**. Jeśli na czerwono świeci się siła, przyspiesz lub dołóż balast w warsztacie.

**Kosmos zaczyna się na wysokości 1 000 m** w umownej skali gry. Pierwsze osiągnięcie tego pułapu daje 50 PB za wyzwanie „Kogut w kosmosie”. Wznoszenie i nurkowanie zmieniają widok płynnie. W powietrzu mijasz balony i różne warstwy chmur, a ponad nimi widać zakrzywiony horyzont Ziemi, gwiazdy, Księżyc i satelitę.

Sprawdzony zestaw to **Skrzynka po jajach, Wiatrak z kuchni, Rakieta na miód i Dodatkowy zbiornik**. Wystarczą poziomy 1, 2 i 4 dla długości rampy, wysokości i paliwa. Po wybiciu trzymaj **A i spację**. Po około 22 sekundach przekroczysz 1 000 m. Żeby wrócić, trzymaj **D**, a przed lądowaniem naciśnij **S** z wyprzedzeniem. Przelot nad przeciwnikiem nie zalicza trafienia.

## Zawartość

- **Akt I** prowadzi z łąki przez wzgórza, las, wybrzeże, morze, klify i pustynię do oazy. Siedmiu przeciwników znika po trafieniu. Metę na 6 000 m można osiągnąć solo.
- **Warsztat** oferuje 12 pojazdów, 18 wariantów skrzydeł i wirników, 18 opcji napędu oraz 12 opcji gadżetów i ładunków. Wlicza to zestaw startowy. Każdy z trzech pasków ulepszeń ma 10 poziomów.
- **Postać** zdobywa EXP, punkty cech, relikty, skórki i rzadkie skrzynki już od pierwszego aktu. Za 13 wyzwań i trafienia wpadają punkty do sklepu bonusowego.
- **Akt II** dodaje wyprawę na Antarktydę, zadania dzienne, kontrakty, trzech bossów i ulepszanie części powyżej +10 z użyciem serc.
- **Dwie osoby** mogą rozegrać pojedynek na zmianę na jednym komputerze albo lecieć razem w sieci lokalnej. [Instrukcja gry przez LAN](game/LAN.md).

### Zapis

Gra zapisuje postać i warsztat po rozliczeniu próby i po zmianie wyposażenia. W Windows używa folderu `%APPDATA%\JeszczeDolece` i pliku `kurczak-v1.sav`. Poprzedni zapis zostaje w pliku z końcówką `.bak`. W wersji Web dane przechowuje przeglądarka, więc otwieraj ten sam plik w tym samym profilu. Przeniesienie pliku, zmiana profilu albo usunięcie danych przeglądarki może odciąć dostęp do zapisu. Wersje Web i Windows mają oddzielne zapisy.

### Zakres wydania

To samodzielna wersja z lokalnym ekwipunkiem i osiągnięciami. Wspólne loty LAN działają w wersji komputerowej. Wersja Web obsługuje grę solo i pojedynek na jednym urządzeniu. Lobby internetowe, Steamworks, Steam Cloud, ekwipunek Steam i handel wymagają osobnego wdrożenia. Przedmioty z lokalnego zapisu nie trafiają na rynek.

## Dokumentacja

| Dokument | Zawartość |
| --- | --- |
| [BALANS.md](BALANS.md) | Wszystkie części, ceny, statystyki, 30 ulepszeń, siła i nagrody przeciwników |
| [PROBA.md](PROBA.md) | Przykładowe przejście kampanii w 39 dni gry i pomiar tempa zakupów |
| [META.md](META.md) | EXP, ekwipunek, skala mapy, kontrakty, bossowie i koszty ulepszeń |
| [KIERUNEK.md](KIERUNEK.md) | Fabuła, wygląd i plany rozwoju, w tym funkcje Steam |
| [LICENCJE.txt](LICENCJE.txt) | Informacje o silniku, zależnościach i fontach |

## Uruchomienie ze źródeł

Zaimportuj `game/project.godot` do Godota 4.8 Standard i wciśnij F5. Główna scena to `Main.tscn`. Do pracy z terminala z katalogu repozytorium służą poniższe polecenia.

```sh
godot --headless --path game --import
godot --path game
```

Skrypty testowe omijają prawdziwy zapis gracza.

```sh
godot --headless --path game --script res://tests/balance.gd
godot --headless --path game --script res://tests/meta.gd
godot --headless --path game --script res://tests/flow.gd
godot --headless --path game --script res://tests/piloting.gd
```

Pierwszy test odtwarza trzy warianty przejścia Aktu I w 39–40 lotach bez bonusów. Drugi sprawdza profil i aktywności polarne. Trzeci obejmuje między innymi zakupy, ponowne zakładanie sprzętu, pojedynek i oba zakończenia. Czwarty obejmuje pierwszy lot, sterowanie, przeciągnięcie, asystę i lądowanie. Sprawdza też pułap trafienia w Pana Słomę, ruch kamery do 7 500 m oraz lot w kosmos z powrotem do oazy. Test finału Aktu II korzysta z przygotowanego profilu. Docelowy czas rozwoju polarnego wymaga dalszych pomiarów z graczami.

## Eksport

Zainstaluj szablony eksportu zgodne z Godot 4.8. Uruchom z głównego katalogu repozytorium po imporcie zasobów. Plik EXE zawiera dane gry. Do wydania dołącz plik licencji.

```sh
mkdir -p game/build/web
godot --headless --path game --export-release Windows build/Jeszcze_dolece.exe
godot --headless --path game --export-release Web build/web/index.html
python3 scripts/offline.py game/build/web game/build/Jeszcze_dolece.html
```

Skrypt składa eksport Web bez wątków w samodzielny HTML. Plik można otworzyć bez serwera w aktualnej przeglądarce z WebGL 2 i obsługą DecompressionStream. Pliki źródłowe z tego repozytorium nie wymagają instalacji usług Steam ani kluczy API.
