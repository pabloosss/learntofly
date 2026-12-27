# Warsztat kurczaka • modele 2D

**65 części, dwa puste miejsca i dodatkowy wariant złożonej parasolki.** Każdy przedmiot ma własny rysunek. Wskaż go kursorem po prawej stronie katalogu, żeby obejrzeć większy model na lewej stronie. Po odsunięciu kursora wraca założona część. Sam podgląd nie pobiera pieniędzy, nie odblokowuje przedmiotu i nie modyfikuje zapisu.

Na rampie widać wybrany pojazd. Po wybiciu kurczak rozkłada skrzydło i zabiera w powietrze napęd oraz ładunek. Podczas pełnego obrotu wszystkie punkty mocowania obracają się z bohaterem. Sześć wirników ma ruchome łopaty. Ich prędkość zależy od pozostałej energii. Worek kukurydzy, worek ziemniaków, silnik traktora i beczkę prochu można rozpoznać po kształcie oraz zawartości.

## Katalog bez uruchamiania gry

Wygeneruj samodzielny plik w Node.js z głównego katalogu repozytorium. Skrypt nie wymaga instalowania paczek.

```sh
node scripts/models/gallery.mjs build/Garaz_kurczaka_v27.html
```

Otwórz plik w przeglądarce. Na początku zobaczysz Bolid z beczki. Wybierz zakładkę i model, użyj strzałek w lewo i w prawo albo przesuń palcem po dużym rysunku. **Pobierz SVG** zapisuje nieruchomy model na przezroczystym tle. W przypadku parasolki wybierz najpierw, czy ma być otwarta, czy złożona. Wirnik w pobranym pliku ma łopaty w stałej pozycji. Do wybranego modelu można wrócić, dopisując do adresu pliku np. `#heli`, `#sled` lub `#omega_engine`.

## Pliki i punkty mocowania

| Rodzina | Kod modeli | Grafika w grze | Mocowanie w komórce 440 × 260 |
| --- | --- | --- | --- |
| 16 pojazdów | [vehicles.mjs](scripts/models/vehicles.mjs) | [vehicles.svg](game/models/vehicles.svg) | Koła i płozy dotykają rampy przy (220, 228). Wysokość pokładu zależy od pojazdu. |
| 19 skrzydeł | [wings.mjs](scripts/models/wings.mjs) | [wings.svg](game/models/wings.svg) | Linki biegną do przelotek (164, 165) i (288, 165). Łopaty powstają w grze na osi (220, 49). |
| 18 napędów i puste mocowanie | [engines.mjs](scripts/models/engines.mjs) | [engines.svg](game/models/engines.svg) | Wylot dyszy znajduje się przy (32, 130). |
| 12 ładunków i gadżetów oraz pusty hak | [loads.mjs](scripts/models/loads.mjs) | [loads.svg](game/models/loads.svg) | Podwieszenie pod tułowiem. Ostatnie dodatkowe pole arkusza zawiera złożoną parasolkę. |

### Pojazdy

![16 pojazdów w kolejności z warsztatu](grafika/pojazdy.svg)

W katalogu miniatury są nieruchome. Duży podgląd pokazuje animacje, a na rampie prędkość obrotu kół zależy od ich promienia i przebytej drogi. [VehicleMotion.gd](game/render/VehicleMotion.gd) odpowiada też za ruch zawieszenia, parę i reakcję na wybicie.

Rysunki w [vehicles.mjs](scripts/models/vehicles.mjs) i [farmers.mjs](scripts/models/farmers.mjs) zawierają osobne warstwy dla ruchomych części. [Generator](scripts/models/layers.mjs) przycina je, umieszcza w jednym arkuszu i zapisuje osie obrotu oraz położenie warstw w [VehicleLayout.gd](game/render/VehicleLayout.gd). Plik ten powstaje razem z arkuszem przy każdym uruchomieniu generatora.

### Skrzydła

![Skrzydła i kadłuby przed zamontowaniem animowanych łopat](game/models/wings.svg)

### Napędy

![Puste mocowanie i osiemnaście napędów od oranżady po Plazmę](game/models/engines.svg)

### Ładunki i gadżety

![Hak, worki, parasolka, sprężyna, cegły, zbiornik, materiały wybuchowe, ciężary i kometa](game/models/loads.svg)

## Edycja i testy

1. Znajdź identyfikator części w [Catalog.gd](game/progression/Catalog.gd) i zmień jej geometrię w odpowiednim pliku `.mjs`. Pole `id` wybiera wygląd. Pole `art` pozostaje używane przez fizykę do rozpoznawania rodzin sprzętu.
2. Uruchom poniższe polecenia. Generator dopasuje kolejność modeli do katalogu i sprawdzi, czy każdy wpis ma rysunek. W repozytorium zachowaj zarówno kod, jak i zbudowane arkusze SVG z ustawieniami importu. Gotowa gra działa bez Node.js.
3. Jeżeli zmieniasz miejsca mocowania, sprawdź [GearModel.gd](game/render/GearModel.gd) oraz [FlightView.gd](game/view/FlightView.gd). Pierwszy plik odpowiada za wycinki arkuszy i wirniki, drugi za pozycje części, linki, pracę napędu i rozkładanie parasolki.

```sh
npm install --prefix scripts/models --no-package-lock
node scripts/models/build.mjs
node scripts/models/build.mjs --check
godot --headless --path game --import
godot --headless --path game --script res://tests/models.gd
godot --headless --path game --script res://tests/equipment.gd
```

Test katalogu sprawdza każdą kartę, jej miniaturę, powrót do założonej części i stan konta. [Test sprzętu](game/tests/equipment.gd) przeprowadza oddzielne loty. [Cennik i statystyki](BALANS.md) oraz [porównanie z Learn to Fly 2](SPRZET.md) zawierają także trzy pojazdy dodane w v27.
