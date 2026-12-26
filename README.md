# Poczta Pod Chmurką

Tytuł roboczy • etap koncepcji • 26.12.2026

## Ustalony kierunek

Tworzymy własną grę o kolejnych próbach lotu i ulepszaniu sprzętu. Inspiracją jest rytm krótkich rozgrywek w Learn to Fly 3. Poniższe pomysły czekają na decyzję.

## Propozycja gry

Po powodzi w dolinie zostały tylko dachy, wieże i wyspy. Gracz prowadzi pocztę lotniczą. Zaczyna na dachu warsztatu z szybowcem z desek i gumową wyrzutnią. Ostatnie zlecenie to dostarczenie żarówki do latarni morskiej podczas burzy.

## Jak wygląda jedna próba

1. Wybierz przesyłkę. Lekki list łatwo dowieźć, ciężka paczka daje więcej monet, a szkło wymaga miękkiego lądowania.
2. Ustaw kąt startu i zwolnij wyrzutnię.
3. Steruj pochyleniem. Nurkuj po prędkość, a potem wykorzystaj ją do wznoszenia. Wypatruj prądów powietrza nad kominami i oszczędzaj dopalacz na ostatnie metry.
4. Wyląduj na dachu odbiorcy. Możesz też zrzucić paczkę do celu w locie i spróbować pobić rekord odległości.
5. Na ekranie wyników zobacz zarobek, rekord i miejsce zakończenia lotu względem celu. Zmień sprzęt lub od razu ponów próbę.

## Progresja

- **Monety** za przebyty dystans nawet przy nieudanej dostawie. Większą część wypłaty daje wykonanie zlecenia. Ponowienie próby jest darmowe.
- **Części** zmieniają zachowanie maszyny. Mocniejsza guma poprawia start, większe skrzydła wydłużają szybowanie, silnik daje ciąg kosztem masy. Kupione części można swobodnie wymieniać.
- **Trasy** odblokowują się po pierwszej dostawie do danej osady. Nowa placówka daje punkt startowy i projekt części. Stare odcinki pozostają dostępne do bicia rekordów.

## Pierwszy prototyp

Proponowany silnik to Godot 4 z GDScript. Widok 2D z boku. Ruch oparty na grawitacji, oporze, sile nośnej i ciągu.

Jedna trasa z warsztatu do młyna, jeden komin, jeden list i dwa ulepszenia do wyboru. Dopalacz i zrzuty zostawiamy na późniejsze testy. Sprawdzamy, czy po kilku próbach gracz potrafi dolecieć dalej samą zmianą techniki i czy czuje różnicę między mocniejszym startem a dłuższym szybowaniem.

## Do ustalenia

Motyw poczty, tytuł, silnik, platformy docelowe i tempo odblokowywania tras. Ceny i odległości dobierzemy po testach lotu.
