# Sprzęt w Jeszcze dolecę! i Learn to Fly 2

**Przedmioty różnią się ceną, parametrami i sposobem działania.** Najbliżej oryginału jest reakcja latawca na strzałki. Po sekundzie skrętu w lewo kierunek szybowania zmienił się o 102,46° w Learn to Fly 2 i 101,98° w Jeszcze dolecę! [Pomiary lotu](PROBA.md#porównanie-sterowania) dotyczą podstawowego sprzętu i latawca. Pozostałe przedmioty porównano na podstawie kodu obu gier.

| Kategoria | Learn to Fly 2 | Jeszcze dolecę! | Najtańszy płatny element w obu grach |
| --- | ---: | ---: | --- |
| [Pojazdy](BALANS.md#pojazdy) | 10 | 16 | The Plank za 25 $ / Skrzynka po jajach za 35 $ |
| [Skrzydła](BALANS.md#skrzydła) | 17 | 19 | Kite za 15 $ / Torba na chleb za 45 $ |
| [Napędy](BALANS.md#dopalacze) | 15 | 19 | Air Balloon za 35 $ / Gazowana oranżada za 65 $ |
| [Ładunki i gadżety](BALANS.md#gadżety-i-ładunki) | 9 | 13 | Sand za 25 $ / Worek kukurydzy za 40 $ |
| **Razem ze startowymi** | **51** | **67** | **46 i 63 pozycji z ceną powyżej zera** |

Liczby obejmują wszystkie wpisy w tabelach sprzętu, także puste miejsca i przedmioty wymagające odblokowania. W SWF trzy kategorie mają pozycję „None”, a startowym ładunkiem jest Snow. Osobną pozycją w cenie 0 $ jest The Brick. W Jeszcze dolecę! zaczynasz z Deską z płotu, Papierem po maśle, bez napędu i z Pustym hakiem. Ulepszenia rampy, baku i sklep za punkty bonusowe są poza tym zestawieniem.

## Co odczujesz w locie

| Sytuacja | Learn to Fly 2 | Jeszcze dolecę! |
| --- | --- | --- |
| Pierwszy lot | Manekin obraca się, lecz bez skrzydeł jego obrót nie skręca wektora szybowania. | Papier pozwala na niewielką korektę toru. Możesz wykonać pełny obrót. |
| Wybicie z aktywnego pojazdu | Liczy się trafienie we właściwe miejsce na mierniku. Siła skoku zależy od wyniku, a impuls zmienia obie składowe prędkości. | E od 68% rozbiegu do krawędzi daje stałą premię poziomą. Na Hulajnodze to 14 km/h. |
| Latawiec | Kite kosztuje 15 $. Przy 33 krokach na sekundę kierunek szybowania nadrabia w każdym kroku 10% różnicy względem dzioba. | Latawiec kosztuje 130 $. Zachowuje tę samą zasadę skrętu po przeliczeniu czasu kroku. Prędkość startowa, opór i wysokość są inne. |
| Powolny lot | Balon, parasol, spadochron i sterowiec mają dodatnią nośność minimalną. | Skrzydła dzielą się na szybowce i wirniki. Parasol ogrodowy jest szybowcem, a Parasolka na haku dodaje 15% bazowego czasu szybowania. |
| Wirnik | Cztery modele mają osobne wartości ciągu, oporu w dwóch osiach, zapasu energii i czasu wygaszania. | Każdy z sześciu modeli ma własny ciąg, opór w obu osiach, tempo obrotu i czas działania. Po wyczerpaniu zapasu łopaty zwalniają wraz ze spadkiem ciągu. |
| Puszczenie dopalacza | Pięć modeli odcina ciąg po puszczeniu. Pięć spala zapas po jednym zapłonie. Cztery mają po cztery stopnie z własnym czasem spalania. | Jedenaście modeli odcina ciąg. Tylko Fajerwerki z młyna wypalają się do końca. Sześć modeli daje po jednym impulsie na naciśnięcie. |
| Rozruch napędu | Rocket Firework ma zwłokę przed pojawieniem się ciągu. Cruise Missile zaczyna od 30% mocy. THOR Ramjet i Omega Drive zmieniają ciąg oraz spalanie zależnie od prędkości. | Fajerwerki startują od razu. Napędy dozowane mają stały nominalny ciąg. Faktyczne przyspieszenie zależy też od kąta i oporu. |
| Trafienie ładunkiem wybuchowym | Jeśli przeszkoda wytrzyma pierwsze uderzenie, po 30 krokach następuje dodatkowy wybuch. | Petarda i Beczka prochu od razu dodają 75 lub 165 punktów siły. Po rozbiciu celu można lecieć dalej, już bez premii. |

## Wirniki w wersji 26

W [modelu lotu](game/physics/FlightPhysics.gd) obrót kadłuba zmienia kierunek ciągu. Kurczak zachowuje rozpęd. Przechylenie przenosi część ciągu na przyspieszenie w poziomie. Po wyczerpaniu energii ciąg maleje liniowo do zera. Okresy w tabeli dotyczą lotu bez premii, z pustym hakiem.

| Model w grze | Odpowiednik w SWF | Pełna moc | Wygaszanie |
| --- | --- | ---: | ---: |
| Wiatraczek | Old Fan | 8,3 s | 0,76 s |
| Wiatrak z kuchni | Propeller | 16,7 s | 1,06 s |
| Żyrokopter | Pomiędzy Propeller i Whirlybird 512 | 25,8 s | 1,29 s |
| Śmigłowiec | Whirlybird 512 | 34,8 s | 1,52 s |
| Ważka | Pomiędzy Whirlybird 512 i The Chopper | 41,7 s | 1,67 s |
| Helikopter ratunkowy | The Chopper | 48,5 s | 1,82 s |

Dla czterech odpowiedników [katalog](game/progression/Catalog.gd) przechowuje współczynniki ciągu, tłumienia, obrotu i grawitacji oraz czasy z SWF. Gra przelicza je z 33 kroków na sekundę na czas symulacji Godota. Pozostają nasze prędkości startowe, progi czerwonego pola, bonusy, asysta celowania i działanie dopalaczy. Dlatego tory lotu mogą różnić się od oryginału.

## Wirniki w wersji 41

Oś wirnika jest pochylona o 8° do przodu, więc poziomy dziób daje ciąg w górę i lekko do przodu. Poziomy opór kadłuba spadł z 0,0035 do 0,0012 na krok oryginału. W pionie pozostał bez zmian. Po wyczerpaniu energii łopaty kręcą się same: poziomo stawiają taki opór jak skrzydło, a opadanie ustala się na prędkości z tabeli. To odejście od oryginału, w którym maszyna po zgaśnięciu spadała.

| Model | Opadanie po zgaśnięciu |
| --- | ---: |
| Wiatraczek | 2,0 m/s |
| Wiatrak z kuchni | 3,6 m/s |
| Żyrokopter | 4,2 m/s |
| Śmigłowiec | 5,5 m/s |
| Ważka | 8,5 m/s |
| Helikopter ratunkowy | 14,0 m/s |

W książce są maksymalnie cztery karty na stronie. Pierwsze trzy strony zawierają szybowce, czwarta skupia podstawowe wirniki, a piąta mieści trzy modele specjalne. W trybach z budżetem przyciski plus i minus nadal przechodzą przez części według ceny.

## Ceny w pliku Learn to Fly 2

Kwoty w nawiasach podano w dolarach gry. Ceny pochodzą z tabel sprzętu i nie przesądzają o dostępności na nowym zapisie. [Pełny cennik Jeszcze dolecę!](BALANS.md#pojazdy) zawiera też parametry każdego modelu.

| Kategoria | Działanie | Przedmioty i ceny |
| --- | --- | --- |
| Pojazdy | Start | None (0) |
| Pojazdy | Rozbieg bez skoku | The Plank (25), The Plank Mark II (125), Good Ol' Sled (750), Bobsleigh (2 500), SuperSlide (10 000) |
| Pojazdy | Skok z miernikiem | Spring Box (100), El Bouncy (500), (ka)Boom Box (2 500), Omega Coil (15 000) |
| Skrzydła | Bez nośności i skrętu wektora szybowania | None (0), The Brick (0) |
| Skrzydła | Szybowanie | Kite (15), Old Glider (200), Hang Glider (800), H.I.G.H. Tech (5 000), UltraLight Trike (1 500), UltraLight Aircraft (7 500), Omeglider (35 000) |
| Skrzydła | Nośność nawet przy małej prędkości | Pingu Balloon (25), Umbrella (125), Parachute (500), Zeppelin (3 500) |
| Skrzydła | Wirnik | Old Fan (350), Propeller (2 250), Whirlybird 512 (5 500), The Chopper (40 000) |
| Napędy | Bez ciągu | None (0) |
| Napędy | Trzymaj klawisz | Propulsor (100), Sugar Rocket (250), Pulse Jet (1 000), THOR Ramjet (10 000), Omega Drive (25 000) |
| Napędy | Jeden zapłon | Air Balloon (35), Canned Air (150), Rocket Firework (800), Cruise Missile (9 500), Balloon Mk.II (25 000) |
| Napędy | Cztery stopnie | "Whistle" Rocket (175), Auxiliary Boosters (1 250), "Lift-Off" (7 500), Solid Booster (25 000) |
| Ładunki | Siła uderzenia | Snow (0), Sand (25), Iron Pellets (175), Cast Iron (1 000), Osmium (10 000), Dark Matter (25 000) |
| Ładunki | Dodatkowy wybuch | Dyna-MIGHT (200), C4 (1 500), Nuclear Warhead (10 000) |

## Jak sprawdzono działanie

W dostarczonym `secure_Learn2Fly.swf` sprawdzono tablice nazw, cen i parametrów oraz funkcje odpowiedzialne za skok, szybowanie, wirniki, zapłon i zderzenia. W Jeszcze dolecę! odpowiadają im [katalog](game/progression/Catalog.gd) i [symulacja](game/flight/FlightSession.gd).

[Test sprzętu](game/tests/equipment.gd) wykonuje osobny lot dla każdego z 67 wpisów. Zmienia jedną pozycję w zestawie startowym. Nie ma przeszkód, premii ani asysty. Osobne próby sprawdzają też wybicie, skręt, opór ponad limitem, paliwo, ponowne użycie napędu, siłę przy 100 km/h i jednorazowe efekty gadżetów. Test nie obejmuje wszystkich kombinacji wyposażenia ani ręcznego rozegrania każdego z 51 wariantów SWF.

Uruchom z katalogu projektu po zaimportowaniu gry w Godocie.

```sh
godot --headless --path game --script res://tests/equipment.gd
```
