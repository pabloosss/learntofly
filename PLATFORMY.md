# Steam i Google Play w wersji 31

Gra działa bez konta platformy. Od wersji 39 ekran zamówień jest ukryty, a poniższy opis dotyczy kodu, który na niego czeka. Wydanie Windows ma lokalną symulację zamówień. Pokazuje przykładowe ceny za 1, 5 i 10 skrzynek, a na potwierdzeniu zawsze **0,00 zł do zapłaty**. Nie wysyła żądań płatniczych. Zapis gry nie jest dowodem własności żadnego przedmiotu na platformie.

## Odpowiedzialność modułów

- [Loot.gd](game/progression/Loot.gd) obsługuje lokalne nagrody, rozchód i zapis. Nadanie, otwarcie i przetopienie przedmiotów offline nigdy nie wywołuje operacji Steam. Nie przewidujemy zamiany lokalnych przedmiotów na handlowe.
- [Services.gd](game/platform/Services.gd) domyślnie działa bez dostawcy. Metoda **attach** przyjmuje adapter zalogowanego konta, czyści poprzednią migawkę i sprawdza **user_id()** oraz **supports(feature)**. Wydanie nie zawiera SDK, kluczy wydawcy ani skonfigurowanego AppID.
- [Store.gd](game/ui/Store.gd) pokazuje szanse przed zakupem i otwarciem. Przy braku usługi lub lokalnym pochodzeniu przedmiotu nie pozwala handlować. Przy aktywnej usłudze panel **Rynek Steam** wyświetla osobny magazyn. Sprzedaż i wymianę ma prowadzić Steam.
- [Crew.gd](game/ui/Crew.gd) i [RecordMarkers.gd](game/ui/RecordMarkers.gd) wykorzystują listę znajomych i rekordy tylko wtedy, gdy adapter ma dane. Bez dostawcy gra pokazuje statystyki gracza i lokalny rekord tygodnia, bez zastępczych profili.

## Kontrakt adaptera

| Funkcja | Wejście lub wynik |
| --- | --- |
| friends(act) | Lista słowników z id, name i dostępnymi polami avatar jako Texture2D, status, activity, distance, altitude, speed, days, bosses, gear i skin |
| ranking(act, scope, period) | Wyniki malejąco dla global, friends lub weekly. Okres tygodniowy jest numerem tygodnia od poniedziałku UTC. Wynik dotyczy jednego aktu |
| submit_run(act, summary) | Przekazuje wynik do weryfikacji. Przed przyjęciem wyniku rankingowego serwer musi potwierdzić sesję i przebieg lotu |
| official_match() | Potwierdzony tryb turniejowy wyłącza efekty reliktów i premie pieniężne. Metoda participation_ticket() zwraca jednorazowy identyfikator pamiątki lokalnej |
| replace_inventory(account, revision, rows, equipped_ids) | Dostawca przekazuje pełną, potwierdzoną migawkę do Services. Wiersz zawiera instance, def, quantity, source, bound, tradable i marketable. Znika każda brakująca instancja, również z listy aktywnych |
| item_action(action, instance, revision) | Obsługuje market, list, trade, equip, remove i open po ponownym sprawdzeniu uprawnień |
| request_smelting(selected, revision) | Słownik instancji i liczby kopii. Serwer sprawdza skład, wykonuje losowanie i rozlicza operację |

## Skrzynki w wersji 31

Identyfikator produktu łączy prefiks coop, typ wood, silver lub gold oraz liczbę sztuk 1, 5 lub 10. Przykładowo **coop.silver.5** oznacza pięć srebrnych skrzynek. Symulacja podaje cenę w groszach i wersję szans 2. Skrzynki sezonowe nie mają produktu w sklepie.

Dla przyszłego ekwipunku platformy serwer musi potwierdzić źródło, brak przypisania do profilu i właściwe uprawnienie do sprzedaży lub wymiany. Adapter dopuszcza źródła playtime, purchase, unseal, forge, trade oraz market. Pomija uprawnienia handlowe przy nieznanym źródle albo braku jawnego bound=false. Serwer przy otwarciu przenosi przypisanie na relikt i ewentualny strój, a przy przetapianiu na wynik, jeśli dowolny składnik był przypisany. Nagrody za bossów i zadania zawsze mają bound=true. Osobne instancje przechowują kopie o różnych ograniczeniach.

Przy włączeniu handlu serwer musi mierzyć aktywność na koncie i rozliczać każdy próg najwyżej raz na dobę UTC dla pary konto–próg. Lokalny zegar i zapis służą wyłącznie do gry offline. Zakupy wymagają niezależnego rozliczenia po potwierdzeniu płatności.

## Przed podłączeniem produkcji

1. Przygotować w Steamworks własne definicje przedmiotów i mapowanie na identyfikatory kolekcji. Osobno skonfigurować możliwość wymiany i sprzedaży. Sprawdzić dostępność oficjalnego rynku dla gry i każdej definicji. Nie oferować handlu domyślnie.
2. Uwierzytelnić gracza po stronie serwera. Tam weryfikować własność, liczbę egzemplarzy, rzadkość i aktywne miejsca. Serwer ma rozstrzygać losowania, rozchód i nagrody. Zapisywać klucz operacji oraz wynik, żeby ponowione żądanie nie naliczyło przedmiotu drugi raz. Po wymianie, sprzedaży, zwrocie lub zużyciu odświeżyć stan. Lokalna kontrola jest pomocą interfejsu i nie chroni przed zmodyfikowanym klientem.
3. Dla każdej platformy pobierać lokalną ofertę, walutę i właściwe identyfikatory produktów. Funkcja checkout_request opisuje zamówienie, a checkout_policy blokuje płatności w tej wersji. Na Steam przewidzieć serwerowe rozpoczęcie, autoryzację użytkownika, finalizację i uzgadnianie zwrotów. Dla Google Play weryfikować token na serwerze, odrzucać duplikaty oraz wstrzymywać nagrodę przy transakcji oczekującej.
4. Przed publikacją ocenić dostępność płatnych losowych nagród i handlu dla danego kraju, wieku i konta. Uzupełnić ankiety klasyfikacji wiekowej i oznaczenia zakupów losowych. Zablokować sprzedaż przy braku pozytywnej decyzji. Przy zamówieniu powiązać wersję prawdopodobieństw z widoczną ofertą. Zmiana ceny lub puli wymaga ponownego potwierdzenia.

## Dokumentacja dostawców

[Steam Inventory](https://partner.steamgames.com/doc/features/inventory) · [Definicje przedmiotów](https://partner.steamgames.com/doc/features/inventory/schema) · [Steam Microtransactions](https://partner.steamgames.com/doc/features/microtransactions/implementation) · [Znajomi](https://partner.steamgames.com/doc/api/ISteamFriends) · [Rankingi](https://partner.steamgames.com/doc/features/leaderboards) · [Zasady Google Play](https://support.google.com/googleplay/android-developer/answer/9858738) · [Weryfikacja zakupów](https://developer.android.com/google/play/billing/security) · [Oznaczenia ESRB](https://www.esrb.org/blog/in-game-purchases-includes-random-items/)
