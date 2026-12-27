extends RefCounted

# Tłumaczenie nawigacji. Nazwy własne i tekst fabularny pozostają polskie.
const WORDS = {
	"Graj":"Play","Nowa gra":"New game","Zapisy":"Saves","Świat":"World","Tydzień":"Week",
	"Wyprawa":"Expedition","Pilot":"Pilot","Ekipa":"Crew","Trasa":"Route","Zadania":"Tasks","Album":"Album","Rozwój":"Skills","Medale":"Medals",
	"Baza":"Base","Lobby":"Lobby","Pojedynek":"Duel","LECIMY!":"LET'S FLY!","JESZCZE RAZ!":"FLY AGAIN!","DALEJ!":"NEXT!","GRAMY!":"PLAY!",
	"Drzewko":"Research tree","Zestaw":"Loadout","Kup":"Buy","Przetop 10":"Smelt 10","Otwórz 1":"Open 1","Zostaw":"Keep","Super!":"Nice!",
	"Moje skrzynki":"My crates","Historia otwarć":"Opening history","Wyjście z gry":"Quit game","Włączone":"On","Wyłączone":"Off",
	"Pomoc przy celu":"Target assist","Zacznij od zera":"Start over","Efekty są wyłączone w zakładce Gra.":"Effects are off in the Game tab.",
	"‹  Wróć":"‹  Back","Bonusy":"Perks","Wczytaj":"Load","Wróć do gry":"Back to game","Wolne miejsce":"Empty slot","W locie":"In flight",
	"W menu":"In menus","Klawiatura":"Keyboard","Pad":"Gamepad","Strzałki":"Arrows","gałka":"stick","krzyżak":"d-pad","Mysz":"Mouse","wybór":"select",
	"zatwierdź":"confirm","wróć":"back","warsztat":"workshop","leć":"fly","podzakładka":"sub-tab","zakładka":"tab","zakładki":"tabs","kup":"buy",
	"szukaj":"search","załóż / zdejmij":"equip / remove","otwórz 1":"open 1","otwórz wszystkie":"open all","przedmiot":"item","skrzynka":"crate",
	"przetop 10":"smelt 10","jeszcze raz":"fly again","dalej":"next","ulepsz":"upgrade","dodaj punkt":"add point","medal":"medal","towar":"item",
	"graj":"play","kategoria":"category","modyfikacje":"modifications","widok":"view",
	"Skrzynki":"Crates","Sklep":"Shop","Relikty":"Relics",
	"Garderoba":"Wardrobe",
	"Znajomi":"Friends","Rankingi":"Leaderboards","Rynek Steam":"Steam Market","Ekwipunek":"Inventory",
	"Statystyki":"Stats","Wyzwania":"Challenges","Kampania":"Campaign",
	"Wróć":"Back","Wyjście":"Exit",
	"Menu główne":"Main menu","Warsztat":"Workshop","Zamknij":"Close","Załóż":"Equip","Zdejmij":"Remove",
	"Otwórz":"Open","Wymień":"Trade","Wszystkie":"All","Aktywne":"Active","Sezon":"Season",
	"Dalej":"Next","Anuluj":"Cancel","Potwierdź":"Confirm","Zobacz":"View","Nowe":"New",
	"Graj dalej":"Resume",
	"Tryby lotu":"Flight modes","Start":"Start",
	"Pauza":"Pause",
	"Leć dalej":"Resume","Przerwij lot":"End flight",
	"Moduły":"Modules","Wstecz":"Back","Pojazdy":"Vehicles","Skrzydła":"Wings",
	"Dopalacze":"Boosters","Gadżety":"Gadgets","Ustawienia":"Settings","Gra":"Game","Obraz":"Display",
	"Dźwięk":"Sound","Sterowanie":"Controls","Język":"Language","Jak grać?":"How to play",
	"Rozdzielczość":"Resolution","Tryb ekranu":"Screen mode",
	"Synchronizacja pionowa":"V-sync","Włączona":"On","Wyłączona":"Off","Pełny ekran":"Fullscreen",
	"Okno":"Windowed","Limit FPS":"FPS cap","Brak":"Off","Wygładzanie menu":"Menu anti-aliasing",
	"Efekty dźwiękowe":"Sound effects","Animacje postaci, pojazdów i menu":"Pilot, vehicle and menu animations",
	"Tak":"Yes","Nie":"No","Postęp zapisuje się po każdym locie i zakupie.":"Auto-save after every flight and purchase.",
	"Głośność ogólna":"Master volume","Lot i silnik":"Wind and engine","Muzyka":"Music",
	"Ścieżka muzyczna nie jest jeszcze dostępna.":"No music tracks are installed yet.",
	"Dziób w górę":"Pitch up","Dziób w dół":"Pitch down","Wyrównanie":"Level off","Dopalacz":"Boost",
	"Wybicie z rampy":"Launch kick","Domyślne":"Defaults","Naciśnij klawisz":"Press a key",
	"Kliknij klawisz, aby go zmienić. Esc anuluje.":"Click a key to rebind it. Esc cancels.",
	"Działają też strzałki i W.":"Arrow keys and W also work.","Spacja":"Space",
	"Klawisz zajęty lub zastrzeżony.":"Key already assigned or reserved.",
	"Lewy przycisk myszy ustawia kierunek, prawy wyrównuje.":"Left mouse steers, right mouse levels off.",
	"Język menu":"Menu language","Polski":"Polski",
	"Wersja angielska obejmuje ustawienia i nawigację. Opisy i fabuła pozostają po polsku.":"English covers settings and navigation. Descriptions and story remain in Polish."
}

static func install():
	var en=Translation.new()
	en.locale="en"
	var pl=Translation.new()
	pl.locale="pl"
	for term in WORDS:
		pl.add_message(term,term)
		en.add_message(term,WORDS[term])
	TranslationServer.add_translation(pl)
	TranslationServer.add_translation(en)
