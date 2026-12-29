# Jeszcze dolecę!

Kurczak został na farmie, a bociany poleciały do ciepłych krajów. Pierwszą maszynę robi z deski i papieru po maśle. Kolejnych części starczy mu aż na Antarktydę.

**Gra 2D na komputer • Godot 4.8 • język polski • solo, pojedynek i LAN**

![Kurczak rusza w stronę bocianów](game/art/running.png)

**[Kurczak • galeria i opis wszystkich 18 póz](grafika/kurczak/)** · [Postać w PNG](grafika/kurczak/Kurczak.png?raw=1) · [Paczka do animacji](grafika/kurczak/Kurczak_18_poz.zip?raw=1)

## Wersja 41 • Każdą część czuć w locie

Ceny pozostały bez zmian. Zmieniło się działanie części, które wcześniej prawie nie wpływały na dystans.

- **Rampa** dodaje wysokość i już nie przyspiesza opadania. Wcześniej wyższa rampa potrafiła skrócić lot z dopalaczem.
- **Pojazd i rozbieg** podnoszą też limit prędkości skrzydeł o 20% swojej premii. Szybszy start pomaga przez cały lot, także z włączonym dopalaczem.
- **Wirniki** ciągną lekko do przodu przy poziomym dziobie. Po zgaśnięciu silnika łopaty kręcą się dalej i kurczak szybuje, zamiast spadać.

Tempo Aktu I sprawdza [test kampanii](game/tests/balance.gd), a działanie części [test zakupów](game/tests/purchases.gd). Liczby są w [balansie](BALANS.md#trzy-paski-ulepszeń) i [opisie sprzętu](SPRZET.md#wirniki-w-wersji-41).

## Wersja 40 • Przeciwnicy w Akcie II

Trasa na biegun ma sześć własnych przeszkód. To obiekty, bez twarzy i oczu. Zasady są takie jak na farmie. Cele pokonuje się po kolei, za słaby cios kończy lot, ale zostawia ślad na następną próbę. Do zdobycia bieguna trzeba rozbić wszystkich.

| Zamek z piasku | Wrak statku | Platforma wiertnicza | Góra lodowa | Stacja polarna | Lodowa twierdza |
| :---: | :---: | :---: | :---: | :---: | :---: |
| ![Zamek z piasku](game/art/foe10.webp) | ![Wrak statku](game/art/foe11.webp) | ![Platforma wiertnicza](game/art/foe12.webp) | ![Góra lodowa](game/art/foe13.webp) | ![Stacja polarna](game/art/foe14.webp) | ![Lodowa twierdza](game/art/foe15.webp) |
| Plaża, 500 m | Ocean, 1 900 m | Ocean, 3 200 m | Kry lodowe, 6 800 m | Fiordy, 12 200 m | Lodowiec, 21 000 m |

W zakładce **Wyprawa** ich obrazki stoją na mapie między przystankami. Kliknięcie pokazuje dystans, wysokość, siłę i nagrodę. Nieznany cel jest cieniem, dopóki nie podlecisz bliżej. Polowanie na morsa pozostaje osobnym lotem bez przeciwników trasy. Progi i nagrody są w [balansie](BALANS.md#cele-aktu-ii).

Dawne zapisy działają. Trasa Aktu II zaczyna się w nich od zamku z piasku, a zdobyty wcześniej biegun pozostaje zdobyty.

## Wersja 39 • Nowe menu

**Jeden pasek na każdym ekranie.** Zakładki **Warsztat, Wyprawa, Ekwipunek, Sklep i Pilot** mają stałe miejsca i klawisze **1–5**. Obok widać pieniądze, w Akcie II także wolne PN, przycisk **Ekipa** i ustawienia. Czerwona strzałka **LECIMY!** stoi zawsze w prawym dolnym rogu i od razu rozpoczyna lot. Osobny plan lotu i Kurnik zniknęły, a ich zawartość trafiła do zakładek.

| Zakładka | Co w niej jest |
| --- | --- |
| [Warsztat](game/ui/Barn.gd) | Cztery miejsca na części i ulepszenia. Kliknięcie części otwiera [listę modeli](game/ui/PartPanel.gd) obok maszyny. Wskazany model od razu widać na maszynie. W Akcie II otwiera się [drzewko](game/ui/ResearchTree.gd) |
| [Wyprawa](game/ui/Trip.gd) | Trasa z celami, zadania, kontrakty, polowania i tryby lotu. Po dotarciu do oazy tutaj zmieniasz akt |
| [Ekwipunek](game/ui/Locker.gd) | Relikty z piecem, [skrzynki](game/ui/Cargo.gd), garderoba i album |
| [Sklep](game/ui/Shop.gd) | Bonusy za PB i zawartość skrzynek |
| [Pilot](game/ui/PilotPage.gd) | Punkty rozwoju, medale, statystyki i baza wypraw |
| [Ekipa](game/ui/Crew.gd) | Rankingi, pojedynek na jednym komputerze i LAN. Lobby i znajomi pojawią się po połączeniu ze Steam |

**Bez myszy.** Każdy ekran obsłużysz [klawiaturą lub padem](game/ui/MenuNav.gd). Pasek na dole pokazuje klawisze działające w danym miejscu, a po naciśnięciu przycisku na padzie zmienia ich nazwy. Pełna lista jest pod **F1**.

**Mniej kliknięć.** Część kupujesz i zakładasz jednym przyciskiem. **Otwórz wszystkie** otwiera cały stos skrzynek i pokazuje wyniki na jednej liście. **Przetop 10** sam wybiera duplikaty i pyta o zgodę. Po locie **Spacja** startuje jeszcze raz, a **Enter** wraca do warsztatu.

Symulacja zakupów w złotych jest ukryta do czasu wprowadzenia płatności. Zasady lotu, ceny części, nagrody i format zapisów pozostały takie jak w wersji 38.

## Wersja 38 • Drzewko rozwoju i ekwipunek

**Akt II** ma jeden widok rozwoju sprzętu. W przystani kliknij wiersz pojazdu, skrzydeł, dopalacza lub gadżetu. [Drzewko](game/ui/ResearchTree.gd) pokaże założony model i kolejne konstrukcje. Kliknij model, żeby sprawdzić wymagania, zbadać i kupić moduły lub zmienić wyposażenie. **Ulepsz sprzęt** przy założonym modelu pokazuje koszt i efekt kolejnego poziomu. Książka z częściami została na farmie w Akcie I.

**Skrzynki** otworzysz bezpośrednio w [ekwipunku](game/ui/Cargo.gd). Wybierz typ po lewej. Po prawej sprawdzisz szanse według rzadkości. Kliknij **Wszystkie nagrody i szanse**, żeby sprawdzić konkretne przedmioty. **Otwórz 1 skrzynkę** zużywa jedną sztukę. Po losowaniu możesz założyć nagrodę, znaleźć ją w kolekcji albo otworzyć kolejną skrzynkę tego samego typu. Z historii otwarć też przejdziesz do wybranej nagrody.

**Relikty** znajdziesz po nazwie lub działaniu. Każda [karta](game/ui/Locker.gd) pokazuje premię. Po kliknięciu zobaczysz, kiedy i jak działa. Przy pięciu zajętych miejscach kliknij **Zamień z aktywnym** i porównaj premie przed wyborem. Zdjęty relikt zostaje w ekwipunku.

Zakładki dzielą jeden pasek nawigacji. Filtry i numer strony są zapamiętywane osobno do zmiany profilu. Z głównego widoku zakładki wrócisz jednym kliknięciem do miejsca, z którego otworzyłeś ekwipunek.

## Wersja 37 • Od podwórka po lodowiec

**Na ziemi** widać nowe detale w sadzie, przy młynie i w warsztacie. W przystani szukaj latarni morskiej i koła ratunkowego. Kogut, jego stroje i sprzęt dostały dodatkowe cieniowanie. Na ekranach badań i wyposażenia mocniej odcinają się krawędzie kart oraz ścieżki między modułami.

**W locie** wypatruj balonu pocztowego, słoneczników, pingwinów, lodospadów i planety z pierścieniami. Zmieniły się rysunki przyrządów, ramp oraz efekty uderzeń. Ze stracha na wróble leci słoma, z młyna wypadają cegły, a przy morsach wirują kawałki lodu.

**W kolekcji** każdy z 48 reliktów ma własną [miniaturę](game/ui/RelicArt.gd). W szczegółach widać rzadkość i nazwę kolekcji. Ten sam przedmiot zobaczysz w podglądzie szans, na taśmie, w historii i w ekwipunku.

Zmiany dotyczą oprawy graficznej. Zasady losowania, fizyka lotu, kolizje i format zapisów pozostały takie jak w wersji 36.

## Wersja 36 • lot, badania i zgodność zapisów

Gra korzysta z dotychczasowych trzech zapisów. Po nieudanym zapisie zakupów, wyposażenia lub badań wraca poprzedni stan. Po przerwaniu lotu sesja jest zamykana. Poprawiono też położenie smugi koguta przy tafli wody.

[Audyt v36 i mapa kodu](AUDYT_v36.md) opisują podział modułów, wyniki porównania z v35 i pomiary czasu CPU. Oba akty mają testy odtwarzające ten sam lot przy 30, 60, 120, 144 i 240 FPS.

## Wersja 35 • Przystań i ładownia

W przystani kliknij wiersz części, żeby przejść do jej drzewka. Każdy wiersz pokazuje tier, własne PN i trzy gałęzie po trzy moduły. Zielona ramka oznacza, że możesz coś zbadać lub kupić. Przed startem plan wyprawy pokazuje trasę, rekord i następny cel. Po locie zobaczysz zarobki, zdobyte PN i skrzynki.

Na farmie i w przystani wybierz **Skrzynki**. [Ładownia](game/ui/Cargo.gd) pokazuje zapasy, szanse i czas do następnej nagrody za aktywną grę. Jeśli zdobędziesz skrzynkę w locie, możesz ją otworzyć z raportu, a potem wrócić do wyników.

Wybierz typ skrzynki, sprawdź szanse i kliknij **Otwórz 1 skrzynkę**. [Taśma](game/ui/Reveal.gd) zatrzymuje się na przyznanym relikcie. Strój ma osobne 1% szansy. Spacja pomija animację. Na ekranie nagrody możesz założyć przedmiot albo przejść do następnej skrzynki. **Historia otwarć** przechowuje osiem ostatnich wyników w tym zapisie, począwszy od wersji 35.

## Wersja 34 • Popisy koguta i lot nad oceanem

**Warsztat.** Daj kogutowi chwilę. Potrafi rzucić samolocikiem z papieru, zapiać, pobiec w miejscu i spróbować odlecieć bez maszyny. Kliknij dwukrotnie dziób lub oko, żeby zapiał. Kliknij dwukrotnie skrzydło lub stopę, żeby pobiegł. Przy trzech szybkich kliknięciach kogut zaczyna wymachiwać skrzydłami. Możesz wyłączyć te reakcje w ustawieniach animacji.

**Lot.** Kogut balansuje na zjeździe, po wybiciu macha skrzydłem, a przy utracie prędkości pedałuje w powietrzu. Przy dopalaniu język łopocze na wietrze. Po pełnym obrocie przez chwilę kręci mu się w oczach. Podwieszony ładunek reaguje na przeciążenia.

**Akt II.** Parasole, boje, kry i tyczki szlaku pomagają ocenić prędkość. Stacje polarne poruszają się razem ze zboczem. Zorza faluje w miejscu, a jej przesunięcie w poziomie wynika z ruchu kamery. Zmiany dotyczą obrazu. Fizyka, sterowanie i parametry wyposażenia pozostały bez zmian.

## Wersja 33 • Trzy ścieżki badań

**Akt I.** Tylko na farmie możesz otworzyć sklep bonusowy i korzystać z zakupów za PB. Po powrocie z przystani odzyskujesz ich działanie. Saldo PB i zakupy zostają w profilu.

**Akt II.** W przystani kliknij **Gadżet** w sekcji **Drzewko rozwoju**. Każdy model ma **9 modułów w trzech gałęziach**. Na przykład w zaczepie ładunku Grot prowadzi do Sieci muszelek, Statecznik do Parasolki, a Akumulator do Dodatkowego zbiornika. Możesz rozwijać wszystkie trzy ścieżki. Sprzęt Omega zdobędziesz przez badania i zakup za gotówkę.

**Gadżety.** W Akcie I znajdziesz zakładki **Lot**, **Napęd**, **Balast** i **Jednorazowe**. W każdej z nich ceny rosną od najniższej. W Akcie II do wyboru dochodzą stateczniki, balon termiczny, wtrysk nitro, bak kriogeniczny, harpun i taran lodowy. [Porównaj ich działanie](META.md#nowe-gadżety-w-akcie-ii).

## Wersja 32 • Kogut pamięta ostatni lot

W **Warsztacie** złap koguta lewym przyciskiem myszy za tułów lub grzebień, unieś go i puść. Spróbuj dotknąć oka, dzioba, skrzydła, stopy albo ogona. Zatrzymaj kursor przy dziobie, a potem daj mu chwilę spokoju. Muszka ma niezły refleks.

- Kogut sprawdza części w katalogu, przymierza stroje i śledzi losowanie. Po eksplozji pieca zostają mu do wytrzepania pióra.
- W powietrzu zerka na zbliżający się cel. Po kilku zderzeniach z tym samym bossem zaczyna wypatrywać go wcześniej. Zwycięstwo usuwa strach przed pokonanym przeciwnikiem.
- Po kraksie pióra i części sprzętu lecą osobno. Kogut poprawia grzebień i wraca do gry. **Zachowujesz wyposażenie.** Przy wyłączonych animacjach interakcje z postacią są wyłączone.

[Wspólny szkielet skórek](game/ui/rig/Rooster.gd) i [gesty](game/ui/rig/Personality.gd) obsługują warsztat, przymierzalnię i nagrody. [Animacja w locie](game/render/PilotMotion.gd) czyta stan lotu. [Fizyka kraksy](game/render/CrashPuppet.gd) działa w widoku, z osobnym krokiem 1/120 s. [Pamięć koguta](game/progression/PilotMemory.gd) przechowuje w profilu cztery ostatnie loty kampanii i liczbę porażek przy każdym celu do pięciu. Starsze zapisy zaczynają z pustą pamięcią.

## Wersja 31 • Skrzynki za czas gry

Wybierz **Kurnik → Ekwipunek → Sklep**. Pasek u góry pokazuje dzisiejszy postęp i czas do następnej skrzynki. Po **30, 60, 90, 120 i 180 minutach** aktywnej gry dostajesz po jednej skrzynce. W locie usłyszysz sygnał i zobaczysz, co wpadło do szafki. Możesz lecieć dalej.

W **Moich skrzynkach** sprawdzisz zawartość i szanse przed otwarciem. Spacja pomija losowanie bez zmiany wyniku. Skrzynki za zadania i bossów oraz ich zawartość pozostają przypisane do profilu. Zakupy pojedyncze i pakiety są symulowane, bez opłat. [Sprawdź ceny, szanse i zasady sezonu](META.md#skrzynki-i-kolekcja).

## Wersja 30 • Kurnik

Z menu głównego albo z warsztatu otwórz **Kurnik**. Każdy zapis ma osobną szafkę, wspólną dla obu aktów.

| Zakładka | Co tu znajdziesz |
| --- | --- |
| Ekwipunek | Pięć miejsc na relikty, przetapianie, garderobę, skrzynki, kolekcje i sklep testowy |
| Kampania | Wybór aktu po dotarciu do oazy, bazę, osiągnięcia, wyzwania, statystyki i zmianę zapisu |
| Załoga | Multiplayer, znajomych, rankingi, rynek Steam i ustawienia |

W **Sklepie** wybierz skrzynkę, obejrzyj zawartość i szanse, a następnie potwierdź wybrany pakiet. Symulacja kosztuje **0,00 zł**. Lokalne skrzynki można otwierać bez klucza. Handel i płatności są wyłączone. Zobacz [zasady kolekcji i przetapiania](META.md#skrzynki-i-kolekcja) oraz [stan przygotowań do integracji](PLATFORMY.md).

**Ustawienia** obejmują obraz, rozgrywkę, dźwięk, sterowanie i język. Opcja QHD uzupełnia Auto, Full HD i 4K. Możesz przypisać pięć klawiszy, ustawić głośność ogólną, efektów i lotu. Kanał muzyki jest przygotowany na przyszłość. Wersja angielska obejmuje nawigację i ustawienia, fabuła i opisy pozostają polskie.

## Wersja 29 • Drzewko rozwoju i moduły

W Akcie II otwórz **Przystań → Drzewko rozwoju**. Wybierz pojazdy, skrzydła, dopalacze lub gadżety. Najedź na model, żeby podświetlić ścieżkę od pierwszego tieru i zobaczyć wymagania. Wybierz **Powiększ +**, aby przewijać tiery kółkiem myszy albo strzałkami w lewo i w prawo.

Kliknij model, żeby zobaczyć moduły. Strzałki pokazują, która ścieżka prowadzi do danej konstrukcji. Po kliknięciu modułu porównaj premie w kolumnach **Teraz** i **Po montażu**. Sam podgląd nic nie kosztuje. Przycisk **Drzewko** lub **Esc** wraca do pełnego widoku.

## Wersja 28 • Z oazy na Antarktydę

Po dotarciu do oazy wybierz **Na Antarktydę!** albo zostań w Akcie I. W warsztacie przycisk **Akty i baza** pozwala przełączać akty i wydawać gwiazdki. Każdy warsztat pamięta własne zakupy, wyposażenie, pieniądze, dzień, rekordy i ustawienia rampy.

W **Przystani** zacznij od lotu na desce surfingowej z liściem palmowym. Potem otwórz **Badania**. Zbadaj trzy moduły w wybranej gałęzi, przejdź do wskazanej strzałką konstrukcji po prawej i zbadaj ją za PN. Za zakup zapłacisz pieniędzmi. W każdej z czterech kategorii możesz rozwijać inną linię sprzętu.

**Cel to 24 km w jednym locie.** Po dotarciu na biegun możesz lecieć dalej po rekordy i kolejne stopnie prestiżu. W [opisie bazy, badań i wypraw](META.md) znajdziesz progi, premie i zasady zapisu.

**Zapisy do v27.** Po wczytaniu starego Aktu II zachowasz dotychczasowe pieniądze i sprzęt w Akcie I. Gra zapyta, czy chcesz ruszyć z oazy. Dawny rekord z mnożnikiem zobaczysz w bazie. Na nowej trasie liczy się rzeczywista odległość.

## Plan rozwoju gry

Wersja 28 wprowadza drugi akt, badania, bazę i prestiż w kampanii. Poniżej opisujemy również dalsze plany, w tym rozbudowę gry sieciowej i integrację ze Steam. Oba akty można ukończyć solo.

### Akt 1 – Ciepłe kraje

Zachowujemy prostą progresję inspirowaną *Learn to Fly 2*. Gracz kupuje sprzęt w sklepie, zdobywa ulepszenia, pokonuje bossów, odblokowuje osiągnięcia i podejmuje wyzwania. Kampania kończy się, gdy kogut dociera do ciepłych krajów. Gracz może w każdej chwili wrócić do Aktu 1, dalej rozwijać wyposażenie i bić rekordy, także po rozpoczęciu Aktu 2.

### Akt 2 – Antarktyda

Kogut ma dosyć tropikalnego upału i postanawia polecieć na Antarktydę. Gracz zaczyna od zera. Dostaje nowy warsztat, rampę, wyposażenie i mapę. Akt 2 ma własną ekonomię, kilkukrotnie dłuższe trasy i znacznie dłuższą progresję.

Oba akty mają **niezależne postępy w ramach jednego profilu**. Rozpoczęcie Aktu 2 zachowuje dorobek Aktu 1. Osiągnięcia, kosmetyki, relikty i baza są wspólne dla obu aktów. Premie ze sklepu za PB działają tylko w Akcie I.

### Drzewka technologiczne w Akcie 2

System badań czerpie inspirację z *World of Tanks*. Każdy pojazd ma własny poziom technologiczny (tier) i indywidualne drzewko z dziewięcioma ulepszeniami. Każdy moduł też ma swój tier. Lepsza wersja modułu zawsze znajduje się na wyższym poziomie.

Odblokowanie kolejnego pojazdu wymaga zbadania konkretnych modułów poprzedniej konstrukcji. Część ulepszeń jest opcjonalna. Drzewka mogą rozgałęziać się na różne linie pojazdów. Zamontowane moduły zmieniają wygląd, animacje i fizykę konstrukcji.

**Przykładowa ścieżka badań**

Deskorolka (tier I) → gumowe koła (tier II) → wzmocniona deska (tier II) → odblokowanie roweru (tier II).

Rower ma własne drzewko, które może prowadzić do motoroweru lub roweru wyścigowego. Oba pojazdy należą do tieru III.

Podobny system badań obejmie pojazdy startowe, szybowce, napędy i pozostałe wyposażenie.

### Ekonomia Aktu 2

- **Punkty nauki (PN)** gracz zdobywa osobno dla każdej używanej konstrukcji i wydaje na badania w jej drzewku.
- **Wolne PN** są wspólne dla wszystkich konstrukcji.
- **Pieniądze** służą do zakupu sprzętu. Gracz najpierw bada technologię za PN, a następnie kupuje ją za pieniądze.

### Endgame i multiplayer

Akt 2 będzie główną częścią długoterminowej rozgrywki. Planujemy w nim następujące funkcje.

- **Rozwój gracza** obejmie metaprogresję, rozbudowę warsztatu i bazy, relikty, kosmetyki oraz prestiż.
- **Wspólna gra** pozwoli na kooperację dla 2–4 graczy i rywalizację dla 2–8 graczy.
- **Kampanie wieloosobowe** potrwają 5–10 dni. Wszyscy uczestnicy zaczną od zera.
- **Rywalizacja** obejmie turnieje, sezony rankingowe, codzienne i tygodniowe wyzwania, rankingi Steam, rekordy znajomych oraz wyścigi z duchami.
- **Tworzenie i udostępnianie poziomów** umożliwią edytor poziomów i Steam Workshop.
- **Przedmioty** trafią do Steam Inventory z możliwością handlu między graczami.

## Wersja 27 • Garaż kurczaka

W warsztacie wybierz **Pojazd** i najedź na kartę, żeby obejrzeć model w ruchu. Podczas zjazdu koła obracają się zgodnie z drogą przebytą po rampie. W skrzynce podskakują jajka, z czajnika bucha para, a w Bocian Expressie korbowód porusza się razem z kołami.

Do [garażu z 16 pojazdami](grafika/pojazdy.svg) trafiły trzy modele. **Bolid z beczki** kosztuje 2 950 $, **Ciuchcia z czajnika** 7 600 $, a **Kombajn odrzutowy** 12 300 $. W bolidzie i kombajnie wciśnij **E** na zielonym polu. Ciuchcia rozpędza się automatycznie. [Pełny cennik i premie](BALANS.md#pojazdy).

W warsztacie i trybach z budżetem pojazdy są ułożone według ceny. Zapisy zachowują numery kupionych części. Ceny i parametry starszych pojazdów pozostają bez zmian.

## Wersja 26 • Lot na wirniku

W warsztacie wybierz **Skrzydła → Wirniki**. Śmigłowiec jest na czwartej stronie. Na piątej, pod przyciskiem **Specjalne**, są Ważka, Omega • Orzeł i Helikopter ratunkowy. Katalog otwiera się na stronie założonej części. Nowa kolejność dotyczy tylko widoku książki. Dotychczasowe zapisy zachowują numery części i ulepszenia.

Wirnik włącza się sam po wybiciu. Z poziomym dziobem kurczak nabiera wysokości. Stuknij **D / →**, żeby pochylić się do przodu i przyspieszyć. **A / ←** odchyla dziób do tyłu, co pozwala wyhamować i zawrócić. **S** poziomuje maszynę, zachowując rozpęd. **Spacja** obsługuje osobny dopalacz. [Parametry wirników i różnice względem Learn to Fly 2](SPRZET.md#wirniki-w-wersji-26).

## Wersja 25 • Kurczak w ruchu

Na [farmie](game/ui/FarmTitle.gd) kurczak zerka na drogowskazy, śledzi bociany i próbuje dokręcić koło. Czasem ucieka mu nakrętka. W [warsztacie](game/ui/PilotRig.gd) wskaż część, zmień wyposażenie albo poczekaj około 10 sekund, aż zacznie ziewać. Po zakupie ulepszenia rampa za drzwiami i stan portfela zmieniają się bez przeładowywania ekranu.

Podczas [lotu](game/render/PilotMotion.gd) pęd powietrza odgina grzebień, przy pikowaniu kurczak podciąga nogi, a przy przeciągnięciu macha skrzydłami. Na [karcie wyników](game/ui/ResultPilot.gd) cieszy się z rekordu, kończy ślizg albo wstaje po kraksie. Animacje pozostawiają fizykę, kolizje i sterowanie bez zmian.

Dodatkowe ruchy można wyłączyć w **Ustawienia → Gra → Animacje postaci, pojazdów i menu**.

## Wersja 24 • Menu na farmie i warsztat

**Kontynuuj** wczytuje ostatnio używany zapis. Przy pierwszym uruchomieniu po aktualizacji gra wybiera najnowszy działający zapis. **Nowa gra** pokazuje, gdzie można rozpocząć kampanię bez nadpisywania postępów. Spacja lub Enter wybiera główną akcję. **Zapisy** pozwalają wybrać dowolny z trzech profili.

W [warsztacie na farmie](game/ui/Barn.gd) kliknij kartę po lewej, żeby otworzyć katalog. Po powrocie [kurczak](game/ui/PilotRig.gd) ma już założone części. Na dole niezależnie ulepszysz długość rozbiegu, wysokość rampy i zapas paliwa. Rampa za drzwiami zmienia rozmiar wraz z zakupami.

| Przedmiot | Co otwiera |
| --- | --- |
| Mapa | Plan lotu w Akcie I lub Ekspedycje w Akcie II |
| Puchar | Medale |
| Tablica | Wyzwania, a w Akcie II również przejście do kontraktów |
| Lustro | Postać, statystyki i wygląd |
| Skrzynki | Ekwipunek, szanse na nagrody i historia otwarć |
| Czerwony katalog | Sklep bonusowy na farmie w Akcie I |
| Koło zębate lub Esc | Ustawienia, zapisy i powrót do menu głównego |

### Obraz i animacje

Wybierz **Ustawienia → Obraz**. Auto rysuje w rozdzielczości okna. Full HD oznacza bufor 1920 × 1080, a 4K oznacza 3840 × 2160. Obraz zostaje dopasowany do ekranu z zachowaniem proporcji. Na monitorze 100 Hz zacznij od włączonej synchronizacji pionowej i limitu Auto. Możesz też wybrać limit 100 FPS. Górny pasek pokazuje odświeżanie zgłoszone przez system i aktualne FPS. Wydajność zależy od komputera. Limit klatek nie zmienia trybu monitora ani tempa fizyki.

Klawisz **F11** przełącza między oknem i pełnym ekranem. W zakładce **Gra** możesz wyłączyć animacje menu. Plik `ekran.cfg` obok zapisów przechowuje preferencje komputera i numer ostatniego zapisu. Format kampanii pozostaje bez zmian.

Grafika menu jest podzielona na [warstwy farmy](game/ui/farm/), [rekwizyty w stodole](game/ui/barn/) i [części postaci](game/ui/rig/). [Ustawienia wyświetlania](game/ui/VideoOptions.gd) są oddzielone od [panelu opcji](game/ui/OptionsPanel.gd).

## Wersja 23 • Przeciwnicy na trasie

Dziewięciu przeciwników dostało nowe sylwetki w stylu młyna z v22. Pan Słoma ma jutowy worek i ptaka na ramieniu, Dziad Borowy to stary dąb z dziuplą, a na szczycie Barona Głaza rośnie mała sosna. W kółkach na dole ekranu widać te same rysunki co na trasie. Dystanse, wymagana siła i nagrody pozostają bez zmian.

| Pan Słoma | Don Śmigło | Dziad Borowy | Kapitan Mewa | Kraken |
| :---: | :---: | :---: | :---: | :---: |
| ![Pan Słoma](game/art/foe0.webp) | ![Don Śmigło](game/art/foe1.webp) | ![Dziad Borowy](game/art/foe2.webp) | ![Kapitan Mewa](game/art/foe3.webp) | ![Kraken](game/art/foe4.webp) |
| **Baron Głaz** | **Faraon Piachu** | **Pan Wąs** | **Baron Kieł** | **Król Lodowca** |
| ![Baron Głaz](game/art/foe5.webp) | ![Faraon Piachu](game/art/foe6.webp) | ![Pan Wąs](game/art/foe7.webp) | ![Baron Kieł](game/art/foe8.webp) | ![Król Lodowca](game/art/foe9.webp) |

### Jak edytować przeciwników

Kształty i kolory są zapisane jako krzywe i wypełnienia SVG w [FarmRivals.gd](game/tests/ink/FarmRivals.gd), [SouthRivals.gd](game/tests/ink/SouthRivals.gd), [Walrus.gd](game/tests/ink/Walrus.gd) i [PolarRivals.gd](game/tests/ink/PolarRivals.gd). Pole rysunku ma 260 × 320 jednostek. [Skrypt przygotowujący tekstury](game/tests/bake_rivals.gd) skaluje je trzykrotnie i zapisuje bezstratne pliki WebP. Gra wykorzystuje tę samą ilustrację do wyświetlenia sylwetki, portretu i odłamków po trafieniu. [Młyn](game/enemies/Windmill.gd) ma osobne, ruchome skrzydła.

Pierwsze polecenie przebuduje wszystkie szesnaście plików po zmianie rysunków. Drugie odświeży import. W trzecim skrypt sprawdzi wymiary i przezroczyste marginesy bez zapisu.

```sh
godot --headless --path game --script res://tests/bake_rivals.gd -- --write
godot --headless --path game --import
godot --headless --path game --script res://tests/bake_rivals.gd
```

W [FlightHud.gd](game/ui/FlightHud.gd) każdy wpis w `FACES` podaje środek i promień portretu. Ustaw kadr tak, by pasek z odległością nie zasłaniał charakterystycznych elementów sylwetki. Położenie portretu nie zmienia strefy trafienia.

## Wersja 21 • moduły gry i synchronizacja

[Audyt, wyniki pomiarów i mapa kodu](AUDYT.md) opisują zmiany względem v20. Fizyka nadal wykonuje 144 kroki na sekundę. Rysowanie i obrys przeszkody korzystają z tych samych współrzędnych. W LAN odległość partnera pozostaje poprawna również wtedy, gdy gracze mają różne mnożniki za oazą. Do wspólnego lotu zaktualizujcie oba komputery. Wersja 21 czyta dotychczasowe trzy zapisy i kopie zapasowe.

## Wersja 20 • Zderzenia i ruch tła

Boss stoi w stałym miejscu na trasie. Podany dystans wskazuje środek przeszkody, więc dziób kurczaka może dotknąć jej krawędzi kilka metrów wcześniej. Siła uderzenia i kierunek lotu wpływają na odbicie i rozrzut odłamków. Młyn na 720 m korzysta z tych samych rysunków co wiatraki na polach. Każde z jego czterech skrzydeł obraca się wokół wspólnej osi i może zatrzymać kurczaka.

## Wersja 19 • Menu na Windowsie

W Full HD tekst ma dwukrotne próbkowanie, a krawędzie kartek i przycisków wygładza MSAA 4×. Po najechaniu myszą przycisk zmienia kolor i zachowuje rozmiar. Synchronizacja pionowa działa także na monitorach poniżej 144 Hz.

Przy aktualizacji istniejącego projektu w edytorze Godota włącz **Mipmaps → Generate** dla plików PNG w `game/art` i `game/bird` i wybierz **Reimport**. Nowy projekt i gotowa paczka Windows mają już pomniejszone wersje grafik.

## Wersja 18 • Full HD i 144 Hz

Gra na Windowsie uruchamia się na pełnym ekranie. **F11** przełącza między oknem a pełnym ekranem. W rozdzielczości **1920 × 1080** po bokach widać więcej trasy. Fizyka wykonuje 144 kroki na sekundę. Liczba wyświetlanych klatek zależy od komputera i ustawień monitora, a w wersji HTML także od przeglądarki.

## Wersja 14 • zderzenia, przylot do oazy i długa wyprawa

**Uderzenie w bossa.** Za słaby cios odrzuca kurczaka do tyłu. Pod napisem „BĘC!” zobaczysz, ile siły zabrakło. Przy mocnym uderzeniu przeciwnik rozpada się na kawałki, a kurczak leci dalej. Wysokość trafienia jest liczona dokładnie w miejscu przecięcia celu, także przy nurkowaniu i powrocie z drugiej strony.

**Finał Aktu I.** Po rozbiciu Faraona Piachu na 5 800 m masz jeszcze 200 m do oazy. Tam zobaczysz lądowanie obok bocianów. Gra zapisuje awans i nagrody już przy przekroczeniu mety. Animację możesz pominąć przyciskiem, spacją, Enterem lub Esc.

**Akt II w wersji 14** prowadził z farmy za oazę. Od wersji 28 nową wyprawę rozpoczynasz bezpośrednio w przystani nad oceanem. [Aktualna trasa i cele polowań](META.md#akt-ii-i-skala-mapy).

### Jak działa zderzenie

[FlightSession.gd](game/flight/FlightSession.gd) zapamiętuje trafiony cel, kierunek, wysokość, siłę i wynik zderzenia. [BossCollision.gd](game/physics/BossCollision.gd) pobiera z ilustracji lewy i prawy obrys sylwetki. Dzięki temu punkt uderzenia wypada na brzegu postaci. [BossEffects.gd](game/render/BossEffects.gd) rysuje odrzut i odłamki. [OasisArrival.gd](game/render/OasisArrival.gd) zawiera scenkę z bocianami. [World.gd](game/world/World.gd) przelicza dystans widoczny na liczniku na rzeczywisty ruch kamery i z powrotem.

## Wersja 13 • kreskówkowa obsada

Na czterech pocztówkach kurczak biegnie, zerka z rampy, dogania bociany i salutuje na biegunie. Na trasie bliższe drzewa, owce, domy i żagle mają wyraźniejsze kontury. Przyciski i zegary używają tej samej palety co ilustracje. Sterowanie, balans i format zapisów pozostały jak w v12.

## Wersja 12 • warsztat, trasa i przeciwnicy

Zajrzyj do szkicownika na drewnianym blacie. W katalogu części leżą na papierze technicznym, a plan lotu pokazuje portret odkrytego celu. Kurczak dostał cztery nowe ilustracje, od pierwszej próby na farmie po finał na biegunie.

W locie spójrz na dwa zegary w prawym dolnym rogu. Na małej tarczy **czerwona strzałka** wskazuje dziób, a **niebieski trójkąt** pokazuje, dokąd naprawdę lecisz. Na dużej tarczy czerwony zakres zaczyna się przy limicie prędkości skrzydła. Z lewej odczytasz dystans i wysokość, a po zanurzeniu głębokość.

Każdy z dziesięciu przeciwników ma własną sylwetkę. Na lodzie rozpoznasz Pana Wąsa po czerwonej czapce, Barona Kła po granatowym mundurze i ułamanym kle, a Króla Lodowca po koronie. Portret przy dolnej krawędzi nadal śledzi cel niezależnie od pułapu.

| Co chcesz zmienić | Gdzie szukać |
| --- | --- |
| Blat, papier, przyciski i strony warsztatu | [Drafting.gd](game/ui/Drafting.gd), [Desk.gd](game/ui/Desk.gd), [Workshop.gd](game/ui/Workshop.gd) |
| Widok lotu, rampa, zegary i podpowiedzi | [FlightView.gd](game/view/FlightView.gd) i [FlightPanel.gd](game/ui/FlightPanel.gd) |
| Pola, las, porty, fale i odbicia | [FlightLandscape.gd](game/render/FlightLandscape.gd) |
| Światło, odległe szczyty, chmury, zorza i orbita | [FlightSky.gd](game/render/FlightSky.gd) |
| Pocztówki i rysunki przeciwników | [game/art](game/art/) zawiera cztery pocztówki PNG oraz pliki od `foe0.webp` do `foe15.webp`. Kadry portretów określa tablica `FACES` w [FlightHud.gd](game/ui/FlightHud.gd). |

Zmiany dotyczą oprawy. Zachowano model lotu, sterowanie, parametry wyposażenia, progi trafienia i format zapisu z v11. [Test spotkań](game/tests/encounters.gd) sprawdza też, czy każdy przeciwnik ma osobną ilustrację.

## Wersja 11 • stabilny lot

Kurczak i sprzęt są teraz rysowane razem, raz na klatkę. Poprzednio kamera potrafiła podczas wznoszenia przeskakiwać między dwiema wysokościami. Przy mrugnięciu poruszają się tylko powieki. Podczas przeciągnięcia pozostają widoczne czerwone obramowanie wskaźnika i podpowiedź o wyrównaniu.

[Pomiar drgań przy 30–240 kl./s](PROBA.md#stabilność-lotu-w-v11) obejmuje ten sam manewr przed poprawką i po niej. Fizyka, przyciski i zapis gry pozostają bez zmian.

## Co zmienia wersja 10

- **Sterowanie.** Krótkie naciśnięcie A na papierze szybciej podnosi tor lotu. Przy dużej prędkości szybowce zataczają szerszy łuk. S wyrównuje dziób, a skrzydło stopniowo wyprowadza kurczaka z zakrętu.
- **Kamera.** Gdy kurczak zaczyna się wznosić lub nurkować, kamera podąża za nim z lekkim opóźnieniem. Przy szybkim locie widać więcej trasy z przodu. Na progu zostaje sam pojazd, a nad kurczakiem rozwija się skrzydło.
- **Krajobraz.** Wokół wiatraków i stodół ciągną się pola i pastwiska. Za doliną widać pasma gór. Nad morzem można minąć wyspy, latarnie i żaglówki. Dalsze obiekty przesuwają się wolniej. Po nawrocie wracasz w te same miejsca.
- **Prędkość.** Wiatr zmienia ton podczas rozpędzania i nurkowania. Tuż nad ziemią kurczak wznieca pył, a nad falami porywa krople wody. Po odbiciu rozbryzg zostaje na powierzchni.

Zobacz [porównanie sterowania v9 i v10](PROBA.md#sterowanie-w-v9-i-v10), [pomiary kamery](PROBA.md#kamera-i-krajobraz-w-v10), [modele sprzętu](MODELE.md) i [różnice względem Learn to Fly 2](SPRZET.md). Ceny, wyposażenie i format zapisu pozostają bez zmian.

## Pierwszy lot

Kliknij **LECIMY!** albo naciśnij spację. Po wybiciu krótko naciśnij **←** albo **A**. Na pierwszych skrzydłach 0,1 s wystarczy na około 6° korekty. Aby zrobić **pełny obrót**, trzymaj **←** albo **→** przez około 3,2 s. Kiedy zobaczysz „360°”, puść klawisz i naciśnij **S**, żeby wyrównać. Na papierowym skrzydle da się też zrobić dwa obroty pod rząd.

**Czerwona strzałka i liczba** pokazują kąt dzioba. **Niebieski trójkąt** wskazuje rzeczywisty kierunek lotu. Jeśli po wznoszeniu trójkąt opada, wyrównaj dziób lub skieruj go lekko w dół, żeby odzyskać prędkość.

Dziób reaguje szybciej niż tor lotu. W czasie szybkiego obrotu kurczak zachowuje rozpęd. Jeśli utrzymasz dziób wysoko, zaczniesz tracić prędkość i siłę nośną. Nurkowanie pozwala się rozpędzić. Dopalacz działa w kierunku dzioba, więc po odwróceniu można lecieć wstecz. Czerwone pole prędkościomierza oznacza większy opór.

| Sterowanie | Działanie |
| --- | --- |
| 1–5, Q i E | Zakładki i podzakładki menu. Na padzie LB, RB, LT i RT |
| Strzałki, Enter | Wybierz i zatwierdź. Na padzie krzyżak lub gałka i A |
| R | Druga czynność na ekranie, na przykład otwórz wszystkie skrzynki. Na padzie X |
| Tab, F1, F10 | Ekipa, pomoc, ustawienia |
| Spacja w menu | Start. Po locie jeszcze raz ten sam lot. Na padzie Y |
| A / strzałka w lewo | Unieś dziób kosztem prędkości |
| D / strzałka w prawo | Zanurkuj, żeby nabrać prędkości lub trafić w cel |
| S lub prawy przycisk myszy | Naciśnij raz, żeby płynnie wyrównać lot |
| Lewy przycisk myszy w locie | Przytrzymaj i wskaż kierunek wokół kurczaka. Puść, aby zachować kąt |
| Spacja w locie | Trzymaj, żeby używać rakiety. Po puszczeniu zachowujesz paliwo. Każdy impuls wymaga osobnego naciśnięcia |
| E | Wybij się na zielonym polu aktywnego pojazdu |
| F | Wyślij paliwo partnerowi w LAN |
| Esc | Wróć lub wstrzymaj lot. W LAN czas płynie dalej |
| F11 | Przełącz pełny ekran w wersji komputerowej |

## Rakiety i fajerwerki

Włącz rakietę na sekundę, puść spację i obserwuj wskaźnik paliwa. Płomień znika od razu, poziom paliwa się zatrzymuje, a kurczak nadal szybuje. Przytrzymaj spację jeszcze raz, aby wykorzystać resztę paliwa.

**Fajerwerki z młyna** to jedyny napęd, który po zapłonie pracuje do wyczerpania zapasu. W starszych zapisach ta część nosiła nazwę „Proch z młyna”. Założone części i zakupy zostają na swoich miejscach.

## Jak trafić w cel

Po pierwszym locie kup dłuższą rampę. Po drugim wystarczy na Gazowaną oranżadę. Już na starcie po wybiciu zobaczysz portret Pana Słomy. Stoi na 400. metrze. Przeleć na wysokości do 40 m. Wystarczy jeden cios z siłą 80 albo kilka słabszych uderzeń w kolejnych lotach kampanii.

**Portret aktualnego przeciwnika** jest widoczny od wybicia z każdej odległości i wysokości, także w kosmosie. Górna karta z wymaganiami Faraona pojawia się co najmniej 3 km przed nim. Przy szybkim locie lub dużej wysokości możesz ją zobaczyć jeszcze wcześniej. Na ostatnich metrach portret ustawia się pod celem. Zielona obwódka oznacza, że masz odpowiednią siłę i wysokość. Jeśli lecisz za wysoko, górna karta podaje, o ile metrów trzeba zejść. Po minięciu celu kółko zostaje za tobą i prowadzi cię przy nawrocie. Asystę podejścia można wyłączyć w ustawieniach.

W Akcie I morze rozciąga się od 2 120 do 3 890 m. Latarnie na obu brzegach pomagają ocenić odległość. Wyrównaj tuż nad falami. Do odbicia potrzebujesz co najmniej 65 km/h i kąta podejścia do 17°. Stromsze wejście w wodę pozwoli zdobyć wyzwania za głębokość.

## Warsztat i nagrody

- Warsztat ma **16 pojazdów, 19 skrzydeł i wirników, 19 opcji napędu oraz 13 gadżetów i ładunków w Akcie I lub 19 w Akcie II** wraz z wyposażeniem początkowym i katalogiem Omega. Długość rozbiegu, wysokość rampy oraz bak mają po 10 poziomów.
- **35 wyzwań** daje gotówkę. Każdy próg można zaliczyć raz. **50 medali** daje punkty bonusowe (PB). Kliknij medal, by zobaczyć jego warunek. Pasek na ekranie wyników otwiera listę nowych nagród.
- W **sklepie bonusowym** w Akcie I znajdziesz 12 pozycji. Osiem ma po trzy poziomy. Pozostałe odblokowują regulację rampy, katalog Omega, powtórki scen i wariometr. W Arcade ulepszenia parametrów za PB są wyłączone.
- Za pierwszy lot w kosmos na wysokość **4 000 m** dostaniesz 50 PB. W teście powrotu do oazy sprawdził się zestaw Bocian Express, skrzydła Omega • Orzeł, napęd Omega • Plazma i Fragment meteorytu z trzema ulepszeniami na poziomie 10. Przytrzymaj spację i skieruj dziób **72° w górę**. Po osiągnięciu 4 020 m zanurkuj pod kątem 57° i naciśnij **S**, gdy wrócisz na wysokość 1 200 m.

## Tryby lotu

| Tryb | Cel i zasady |
| --- | --- |
| Kampania | W Akcie I rozbij siedem przeszkód i doleć do oazy na 6 000 m. Akt II prowadzi na Antarktydę i dodaje kontrakty, zadania dzienne, bossów oraz ulepszenia powyżej +10. |
| Seria | Spróbuj rozbić wszystkie siedem celów w jednym locie, korzystając z własnego sprzętu. Dostajesz nagrody za nowe wyzwania i medale. Przeciwnicy w kampanii zachowują swój stan. |
| Klasyczny | Zbuduj maszynę od zera i pokonaj 6 km bez przeszkód. Ten tryb ma osobny sprzęt i saldo. |
| Arcade | Złóż zestaw za 1 000, 5 000 lub 25 000 $. Wymiana części zwraca ich pełną cenę. Każde kolejne 150 punktów rekordu w danym budżecie daje 1 PB. |
| Dwie osoby | Rozegraj pojedynek na zmianę na jednym komputerze albo lećcie razem w [sieci lokalnej](game/LAN.md). |

### Zapis

Gra zachowuje dotychczasowe zakupy za PB i zdobyte odznaki ze starszego zapisu. Zapisuje postać i warsztat po rozliczeniu próby i po zmianie wyposażenia. W Windows trzy sloty w folderze `%APPDATA%\JeszczeDolece` mają nazwy `kurczak-v1.sav`, `kurczak-v1-2.sav` i `kurczak-v1-3.sav`. Poprzedni zapis zostaje w pliku z końcówką `.bak`. W wersji Web dane przechowuje przeglądarka, więc otwieraj ten sam plik w tym samym profilu. Przeniesienie pliku, zmiana profilu albo usunięcie danych przeglądarki może odciąć dostęp do zapisu. Wersje Web i Windows mają oddzielne zapisy.

### Zakres wydania

To samodzielna wersja z lokalnym ekwipunkiem i osiągnięciami. Wspólne loty LAN działają w wersji komputerowej. Wersja Web obsługuje grę solo i pojedynek na jednym urządzeniu. Lobby internetowe, Steamworks, Steam Cloud, ekwipunek Steam i handel wymagają osobnego wdrożenia. Przedmioty z lokalnego zapisu nie trafiają na rynek.

## Dokumentacja

| Dokument | Zawartość |
| --- | --- |
| [AUDYT_v36.md](AUDYT_v36.md) | Mapa modułów, testy obu aktów, zgodność zapisów oraz pomiary CPU |
| [MODELE.md](MODELE.md) | Galeria modeli 2D, pobieranie SVG, punkty mocowania i edycja |
| [BALANS.md](BALANS.md) | Wszystkie części, ceny, statystyki, 30 ulepszeń, siła i nagrody przeciwników |
| [SPRZET.md](SPRZET.md) | Ceny i działanie wyposażenia w obu grach, zakres testów i najważniejsze różnice |
| [PROBA.md](PROBA.md) | Kampania w 28 dni gry, porównanie sterowania i pomiary ruchu tła |
| [META.md](META.md) | EXP, ekwipunek, skala mapy, kontrakty, bossowie i koszty ulepszeń |
| [KIERUNEK.md](KIERUNEK.md) | Fabuła, wygląd i plany rozwoju, w tym funkcje Steam |
| [LICENCJE.txt](LICENCJE.txt) | Informacje o silniku, zależnościach i fontach |

## Uruchomienie ze źródeł

Zaimportuj `game/project.godot` do Godota 4.8 Standard i wciśnij F5. Główna scena to `Main.tscn`. Do pracy z terminala z katalogu repozytorium służą poniższe polecenia.

```sh
godot --headless --path game --import
godot --path game
```

### Testy

W katalogu głównym uruchom zestaw za pomocą Pythona 3. Skrypt tworzy katalog tymczasowy i porównuje loty przy 30, 60, 120, 144 i 240 FPS. Opcjonalne flagi uruchamiają dodatkowo test LAN na 127.0.0.1 i pomiar czasu CPU.

```sh
python3 scripts/test.py
python3 scripts/test.py --loopback --profile
```

Pojedynczą próbę możesz uruchomić bez Pythona po zaimportowaniu gry.

```sh
godot --headless --path game --script res://tests/impacts.gd --fixed-fps 144
```

[Test kampanii](game/tests/balance.gd) przy ręcznym kroku 1/60 s kończy Akt I po 27, 26 i 34 lotach w trzech wariantach sterowania. [Testy sprzętu](game/tests/equipment.gd) obejmują 67 pozycji farmy, a [test badań](game/tests/research.gd) przechodzi przez 73 modele i 657 modułów przystani. Osobne próby sprawdzają oba finały, przejścia między krainami, obrysy szesnastu celów, [trasę Aktu II](game/tests/south.gd), działanie szafki, losowanie oraz cofanie operacji po błędzie zapisu. Szczegóły i zakres pomiarów zawiera [raport v36](AUDYT_v36.md).

## Eksport

Zainstaluj szablony eksportu zgodne z Godot 4.8. Uruchom z głównego katalogu repozytorium po imporcie zasobów. Plik EXE zawiera dane gry. Do wydania dołącz plik licencji.

```sh
mkdir -p game/build/web
godot --headless --path game --export-release Windows build/Jeszcze_dolece.exe
godot --headless --path game --export-release Web build/web/index.html
python3 scripts/offline.py game/build/web game/build/Jeszcze_dolece.html
```

Skrypt składa eksport Web bez wątków w samodzielny HTML. Plik można otworzyć bez serwera w aktualnej przeglądarce z WebGL 2 i obsługą DecompressionStream. Pliki źródłowe z tego repozytorium nie wymagają instalacji usług Steam ani kluczy API.
