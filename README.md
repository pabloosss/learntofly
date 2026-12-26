# Gra o lataniu

**Ustalony kierunek** — bardzo prosta gra o biciu rekordu lotu. Inspiracją jest tempo kolejnych prób w Learn to Fly. Gracz ma szybko zrozumieć sterowanie i od razu chcieć spróbować jeszcze raz.

## Historia i metaprogresja — ustalone

- **Motywacja** — inne zwierzęta śmieją się z kurczaka, gdy próbuje latać. Chce im udowodnić, że potrafi.
- **Finał głównej gry** — kurczak dolatuje do ciepłych krajów. Lądowanie tam kończy pierwszą wyprawę.
- **Po ukończeniu gry** — gracz odblokowuje drugą wyprawę. Tym razem kurczak sam stawia sobie cel. Chce dolecieć na Antarktydę.

## Propozycja scen bez dialogów

Na podwórku kurczak próbuje wystartować za odlatującymi gęsiami. Wpada dziobem w siano. Słyszy śmiech, otrzepuje pióra i wyciąga ze sterty deskę na pierwszą rampę.

W finale ląduje na plaży i wysyła na farmę pocztówkę ze swoim zdjęciem pod palmą. Zwierzętom opadają szczęki. Tymczasem kurczak na plaży obraca globus, wskazuje skrzydłem Antarktydę i zakłada gogle.

Do ustalenia pozostaje, które ulepszenia gracz zachowa na drugą wyprawę.

## Bohater i lot

Wybrany kierunek to **wariant C** z planszy trzech chudych kogutów. Kurczak pochyla się do startu na długich, ugiętych nogach. Ma drobny biały tułów, krótkie skrzydła z czarnymi końcówkami, kanciastą szyję i ogromne oczy z malutkimi źrenicami. Jego znak rozpoznawczy to trzy długie, czerwone pasma grzebienia rozwiane do tyłu. Nawet przed ryzykownym skokiem uśmiecha się pod dziobem.

Do oceny w dopracowanej wersji C pozostają lekko uniesiony kącik dzioba, dłuższe środkowe pasmo grzebienia i mocniejszy kontur. Po kraksie szyja może składać się jak harmonijka. Ryszard to imię robocze.

Inspiracją jest poziomy lot w Learn to Fly 2. Kamera śledzi bohatera z boku. Gracz reguluje kąt lotu i wybiera moment użycia dopalacza. Po lądowaniu widzi dystans, rekord i zarobek. Może od razu powtórzyć próbę lub zajrzeć do warsztatu.

## Warsztat i wyposażenie

Na jednym ekranie pokazujemy długość i wysokość rampy, zapas paliwa oraz cztery pola sprzętu. Styl odręcznych szkiców i przypiętych kartek. Po prawej duży przycisk „Lecimy!” i nawigacja.

| Pole | Warianty do przetestowania |
| --- | --- |
| Pojazd startowy | Szybki zjazd lub dodatkowe wybicie na końcu rampy |
| Skrzydła | Szybowce, sprzęt spowalniający opadanie i śmigłowce dające chwilowe wznoszenie |
| Dopalacz | Sterowany, jednorazowy do wyczerpania paliwa lub cztery oddzielne impulsy |
| Ładunek | Obciążniki i ładunki wybuchowe do pokonywania przeszkód |

Sprzęt ma być widoczny na kurczaku. Chcemy, by różne zestawy sprawdzały się przy biciu rekordów dystansu, wysokości i prędkości. Rozważamy dwa dodatkowe systemy metaprogresji. Kurnik i wynalazki są propozycjami.

## Steam i rzadkie skrzynki

Planujemy osiągnięcia i przedmioty w ekwipunku Steam. Po ukończonym locie gracz ma niewielką szansę zdobyć skrzynkę z przedmiotem. Nagrodę pokazujemy w podsumowaniu lotu.

**Propozycja do testów** — 1% szansy po każdym ukończonym locie, czyli średnio jedna skrzynka na 100 lotów. To losowanie bez gwarantowanego terminu. Przy balansowaniu mierzymy też czas między nagrodami. Proponujemy darmowe otwieranie i kosmetyki bez wpływu na wynik, np. nakrycia głowy, malowania skrzydeł i smugi. Handel na Steam pozostaje do weryfikacji.

## Multiplayer w późniejszym etapie

Najpierw dopracujemy tryb solo. Pomysły na wspólną grę to wyścig do mety, najdalszy lot w pięciu próbach, równy budżet na sprzęt, turniej na dziesięć dni gry, chaos z przeszkadzaniem rywalom i loty przeciw zapisanym duchom znajomych.

## Propozycja pierwszego prototypu

Godot 4, GDScript, widok 2D z boku. Jeden przycisk, jeden wynik w metrach, jedna waluta. Tytuł pozostaje otwarty.

1. Naciśnij spację, żeby wystartować z rampy.
2. W powietrzu przytrzymaj spację, żeby włączyć dopalacz. Puść, żeby oszczędzić paliwo. Cała sztuka polega na wyborze momentu.
3. Miń chorągiewkę poprzedniego rekordu. Po lądowaniu od razu zobacz dystans, zarobek i trzy przyciski ulepszeń.
4. Kup ulepszenie albo od razu naciśnij spację, żeby powtórzyć lot. Start jest darmowy.

## Ulepszenia w uproszczonym prototypie

| Zakup | Co zmienia w następnej próbie |
| --- | --- |
| Rampa | Większa prędkość na starcie |
| Skrzydła | Wolniejsze opadanie po wyłączeniu dopalacza |
| Zbiornik | Dłuższy czas działania dopalacza |

Każdy metr daje monetę, także bez nowego rekordu. Pierwszy lot powinien wystarczyć na dowolne jedno ulepszenie. Kolejne progi odległości zaznaczamy w świecie. Pierwszy cel testowy to 100 m.

## Co sprawdzamy

Pierwsze loty trwają około 5–10 sekund. Powtórka wymaga jednego kliknięcia lub naciśnięcia spacji. Sprawdzamy, czy krótkie impulsy w odpowiednim momencie pozwalają poprawić wynik bez zakupów i czy każdy zakup wyraźnie zmienia lot.

Poza prototypem zostają scenki fabularne, druga wyprawa, dostawy, ekwipunek, drzewka badań i dodatkowe waluty.
