# Próba przejścia Aktu I

**Oaza w dniu 39 bez ręcznego sterowania.** Pierwsza próba dała 124 m i 66 $. W piątym locie kurczak rozbił Pana Słomę. Siódmy cel padł w dniu 38, a w następnym locie kurczak doleciał do oazy. Łącznie zdobył 78 477 $, wydał 55 875 $ i zakończył kampanię z saldem 22 602 $.

Na starcie gracz ma 0 $, podstawowy sprzęt i wszystkie paski ulepszeń na poziomie zerowym. Asysta jest włączona. W głównej próbie gracz po wybiciu z rampy **trzyma spację do końca lotu**. Używa wyłącznie pasywnych pojazdów. Nie wydaje punktów postaci ani PB, nie korzysta z reliktów i nie dostaje pomocy od partnera.

## Kolejność zakupów

Zakupy w danym wierszu wykonuj po kolei, gdy tylko wystarczy pieniędzy. Liczby przy długości i wysokości rampy oraz paliwie to docelowe poziomy. Dzień w tabeli wskazuje udane trafienie na końcu danego etapu.

| Dzień | Cel | Dystans celu | Uderzenie / próg | Zakupy od poprzedniego celu |
| --- | --- | --- | --- | --- |
| 5 | Pan Słoma | 400 m | 102 / 80 | Długość 1, Gazowana oranżada, Torba na chleb, wysokość 1, Skrzynka po jajach, wysokość 2, Latawiec |
| 9 | Don Śmigło | 720 m | 168 / 120 | Worek ziemniaków, Rakieta z odpustu, paliwo 1, Parasol ogrodowy, paliwo 2 |
| 13 | Dziad Borowy | 1 100 m | 218 / 160 | Wysokość 3, długość 2, Kacze lotki |
| 17 | Kapitan Mewa | 1 850 m | 233 / 220 | Paliwo 3 i 4, Paleta cegieł, wysokość 4, długość 3, Taczka sąsiada, Proch z młyna |
| 24 | Kraken | 2 950 m | 281 / 280 | Żagiel z kutra, paliwo 5 i 6, Kowadło |
| 32 | Baron Głaz | 4 300 m | 345 / 340 | Rakieta na miód, Płaszczka |
| 38 | Faraon Piachu | 5 800 m | 403 / 400 | Paliwo 7 i 8, Fragment meteorytu |
| 39 | Oaza | 6 000 m | — | Bez kolejnych zakupów |

## Co warto obserwować podczas gry

- Pierwsze cztery loty zakończyły się na 124, 144, 309 i 386 m. Po zakupie Latawca kurczak dotarł do pierwszego przeciwnika i pokonał jeszcze 103 m.
- W dniu 20 kurczak dotarł do Krakena, ale miał tylko 236 siły. Dwa poziomy paliwa zwiększyły ją do 241. Dopiero Kowadło pozwoliło przekroczyć próg o jeden punkt.
- Najdłuższe przerwy między zakupami trwały po cztery dni. W dniach 28–31 gracz odkładał na Płaszczkę za 10 600 $, a w dniach 34–37 na Fragment meteorytu za 16 500 $.
- Po ostatnim uderzeniu kurczak zatrzymał się na 5 937 m, czyli 63 m przed metą. W następnym locie miał wolną drogę i dotarł do mety z tym samym wyposażeniem.

## Wpływ krótkiej korekty

W obu dodatkowych próbach gracz po 0,25 s w powietrzu wychyla ster na 0,20 s. Puszcza klawisz i po 0,70 s od wybicia naciska **S**, aby wyrównać. W każdym locie trzyma też spację. Kolejność zakupów jest identyczna.

| Sterowanie | Pierwszy cel | Kraken | Faraon | Oaza |
| --- | --- | --- | --- | --- |
| Sama spacja | Dzień 5 | Dzień 24 | Dzień 38 | Dzień 39 |
| Spacja, krótko A, potem S | Dzień 5 | Dzień 24 | Dzień 38 | Dzień 39 |
| Spacja, krótko D, potem S | Dzień 5 | Dzień 29 | Dzień 39 | Dzień 40 |

## Powrót z kosmosu

Test pilotażu używa zestawu z dnia 38. Taczka sąsiada, Płaszczka, Rakieta na miód i Fragment meteorytu przy poziomach rampy 3 i 4 oraz paliwie 8 pozwalają przekroczyć 1 000 m. Test przytrzymuje A i spację, na 1 010 m zmienia A na D, a przy zejściu do 150 m wyrównuje klawiszem S. Kurczak osiąga 1 036 m wysokości, pokonuje Faraona i dociera do oazy w jednym locie.

## Powtarzanie pomiaru

Z katalogu zawierającego folder `game` uruchom polecenie

```sh
godot --headless --path game --script res://tests/balance.gd
```

Skrypt korzysta z bieżących plików `Data.gd` i `Sim.gd`. Symulacja działa w 60 Hz. Dla próby głównej skrypt wypisuje zakupy, wypłatę i saldo każdego dnia. Sprawdza kolejność trafień, ich siłę, uzyskane premie, rozliczenie salda i dotarcie do oazy. W próbach z korektą sprawdza też, czy po puszczeniu klawisza ster zachowuje wychylenie i czy S je zeruje.

Wynik poza zakresem 5–7 prób do pierwszego celu lub 30–42 do mety powoduje ostrzeżenie w teście. Gra nie ma limitu liczby dni. Wyniki opisują jedną listę zakupów. Ocenę trudności dla początkujących trzeba uzupełnić próbami z udziałem graczy.
