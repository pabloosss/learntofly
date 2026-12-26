# Gra o lataniu

**Ustalony kierunek** — bardzo prosta gra o biciu rekordu lotu. Inspiracją jest tempo kolejnych prób w Learn to Fly. Gracz ma szybko zrozumieć sterowanie i od razu chcieć spróbować jeszcze raz.

## Propozycja pierwszego prototypu

Godot 4, GDScript, widok 2D z boku. Jeden przycisk, jeden wynik w metrach, jedna waluta. Faworytem na bohatera jest kurczak. Tytuł pozostaje otwarty.

**Pomysł na cel gry** — kurczak chce dogonić klucz dzikich gęsi odlatujących na zimę. W krótkim intro rozbiega się, macha skrzydłami i ląduje dziobem w sianie. Po chwili wyciąga z siana deskę na pierwszą rampę. Przy ostatnim progu dystansu dogania gęsi i zajmuje miejsce w kluczu. Gęsi wyznaczają stały cel, więc gracz może próbować bez limitu czasu.

1. Naciśnij spację, żeby wystartować z rampy.
2. W powietrzu przytrzymaj spację, żeby włączyć dopalacz. Puść, żeby oszczędzić paliwo. Cała sztuka polega na wyborze momentu.
3. Miń chorągiewkę poprzedniego rekordu. Po lądowaniu od razu zobacz dystans, zarobek i trzy przyciski ulepszeń.
4. Kup ulepszenie albo od razu naciśnij spację, żeby powtórzyć lot. Start jest darmowy.

## Ulepszenia

| Zakup | Co zmienia w następnej próbie |
| --- | --- |
| Rampa | Większa prędkość na starcie |
| Skrzydła | Wolniejsze opadanie po wyłączeniu dopalacza |
| Zbiornik | Dłuższy czas działania dopalacza |

Każdy metr daje monetę, także bez nowego rekordu. Pierwszy lot powinien wystarczyć na dowolne jedno ulepszenie. Kolejne progi odległości zaznaczamy w świecie. Pierwszy cel testowy to 100 m.

## Co sprawdzamy

Pierwsze loty trwają około 5–10 sekund. Powtórka wymaga jednego kliknięcia lub naciśnięcia spacji. Sprawdzamy, czy krótkie impulsy w odpowiednim momencie pozwalają poprawić wynik bez zakupów i czy każdy zakup wyraźnie zmienia lot.

Poza prototypem zostają fabuła, dostawy, ekwipunek, drzewka badań i dodatkowe waluty.
