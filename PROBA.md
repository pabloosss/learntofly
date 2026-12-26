# Próba przejścia Aktu I

**Oaza w dniu 31.** Wszystkich siedmiu przeciwników dało się pokonać ze sprzętem kupionym wyłącznie za wypłaty z lotów i premie za trafienia. Po zakończeniu kampanii zostało 18 232 $. Wpływy wyniosły 67 207 $, a zakupy 48 975 $.

Test zaczyna się z pustym portfelem, podstawowym zestawem i rampą na poziomie zerowym. Asysta jest włączona. Gracz po zjeździe z rampy trzyma **A przez pierwszą sekundę** i **spację przez cały lot**. Używa wyłącznie pojazdów pasywnych. Nie wydaje punktów postaci ani PB, nie korzysta z reliktów i nie dostaje pomocy.

## Kolejność zakupów

Zakupy w danym wierszu wykonuj po kolei, gdy tylko wystarczy pieniędzy. Liczby przy rampie i paliwie oznaczają docelowy poziom. Dzień w tabeli to udane trafienie na końcu danego etapu.

| Dzień | Cel | Dystans celu | Uderzenie / próg | Zakupy od poprzedniego celu |
| --- | --- | --- | --- | --- |
| 3 | Pan Słoma | 100 m | 87 / 80 | Długość 1, Gazowana oranżada, Torba na chleb |
| 6 | Don Śmigło | 240 m | 127 / 120 | Wysokość 1, Skrzynka po jajach, wysokość 2, Latawiec, Worek ziemniaków |
| 8 | Dziad Borowy | 400 m | 179 / 160 | Rakieta z odpustu, paliwo 1, Parasol ogrodowy |
| 11 | Kapitan Mewa | 1 000 m | 225 / 220 | Paliwo 2, wysokość 3, długość 2, Kacze lotki, paliwo 3 |
| 18 | Kraken | 2 200 m | 308 / 280 | Paliwo 4, Paleta cegieł, wysokość 4, długość 3, Taczka sąsiada, Proch z młyna, Albatros |
| 24 | Baron Głaz | 3 250 m | 350 / 340 | Kowadło, paliwo 5 i 6, Rakieta na miód |
| 31 | Faraon Piachu | 4 500 m | 405 / 400 | Płaszczka, Silnik traktora, paliwo 7 i 8 |

## Miejsca do obserwacji

- W dniach 14–17 gracz cztery razy powtarza próbę bez zakupu. Odkłada na Albatrosa za 6 800 $. To najdłuższa przerwa między zakupami na tej trasie.
- U Barona Głaza przy sile 316 brakuje 24 do progu. Rakieta na miód podnosi wynik do 350.
- W dniu 30 Faraon dostaje uderzenie o sile 399. Dodatkowy poziom paliwa wystarcza do pokonania go i pokrycia ostatnich 100 m do oazy w tym samym locie.
- Przy trzymaniu A przez 0,90 s kampania zajęła 32 dni, a przy 1,05 s zajęła 31 dni. To sprawdzenie jednej listy zakupów w symulacji 60 Hz. Próby z udziałem nowych graczy będą potrzebne do oceny trudności.

## Powtarzanie pomiaru

Z katalogu zawierającego folder `game` uruchom polecenie

```sh
godot --headless --path game --script res://tests/balance.gd
```

Skrypt korzysta z bieżących plików `Data.gd` i `Sim.gd`. Drukuje zakupy, wypłatę i saldo każdego dnia. Sprawdza kolejność trafień, ich siłę, uzyskane premie, rozliczenie salda i dotarcie do oazy. Zakres 25–35 dni jest punktem odniesienia do strojenia gry. Wyjście poza zakres powoduje ostrzeżenie w teście. Zapis gracza pozostaje bez zmian.
