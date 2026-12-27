extends RefCounted

# Tłumaczenie nawigacji. Nazwy własne i tekst fabularny pozostają polskie.
const WORDS = {
	"Kontynuuj":"Continue","Graj":"Play","Nowa gra":"New game","Zapisy":"Saves","Kurnik":"Henhouse","Załoga":"Crew","Świat":"World","Tydzień":"Week","Znajomi • wyniki":"Friends • scores",
	"Skrzynki":"Crates","Osiągnięcia":"Achievements","Sklep":"Shop","Relikty":"Relics",
	"Przetapianie":"Smelting","Garderoba":"Wardrobe","Specjalne":"Special","Kolekcje":"Collections",
	"Znajomi":"Friends","Rankingi":"Leaderboards","Rynek Steam":"Steam Market","Ekwipunek":"Inventory",
	"Statystyki":"Stats","Wyzwania":"Challenges","Akty i baza":"Acts & base","Kampania":"Campaign",
	"Dziennik":"Logbook","Wróć":"Back","Wyjście":"Exit","Opcje":"Options","Karta pilota":"Pilot card",
	"Menu główne":"Main menu","Warsztat":"Workshop","Zamknij":"Close","Załóż":"Equip","Zdejmij":"Remove",
	"Otwórz":"Open","Wymień":"Trade","Wszystkie":"All","Aktywne":"Active","Sezon":"Season",
	"Dalej":"Next","Anuluj":"Cancel","Potwierdź":"Confirm","Zobacz":"View","Nowe":"New","Przymierz":"Try on",
	"Znajomi i rankingi":"Friends & scores","Graj dalej":"Resume","Zmień zapis":"Switch save",
	"Przystań":"Harbour","Tryby lotu":"Flight modes","Start":"Start","Akt I  •  Na południe":"Act I  •  South",
	"Akt II  •  Antarktyda":"Act II  •  Antarctica","Plan lotu":"Flight plan","Pauza":"Pause",
	"Ekspedycje":"Expeditions","Postać":"Pilot","Leć dalej":"Resume","Przerwij lot":"End flight",
	"Badania":"Research","Moduły":"Modules","Wstecz":"Back","Pojazdy":"Vehicles","Skrzydła":"Wings",
	"Dopalacze":"Boosters","Gadżety":"Gadgets","Ustawienia":"Settings","Gra":"Game","Obraz":"Display",
	"Dźwięk":"Sound","Sterowanie":"Controls","Język":"Language","Jak grać?":"How to play",
	"F11   •   pełny ekran":"F11   •   fullscreen","Rozdzielczość":"Resolution","Tryb ekranu":"Screen mode",
	"Synchronizacja pionowa":"V-sync","Włączona":"On","Wyłączona":"Off","Pełny ekran":"Fullscreen",
	"Okno":"Windowed","Limit FPS":"FPS cap","Brak":"Off","Wygładzanie menu":"Menu anti-aliasing",
	"Efekty dźwiękowe":"Sound effects","Animacje postaci, pojazdów i menu":"Pilot, vehicle and menu animations",
	"Pomijaj plan w grze solo":"Skip flight plan in solo mode","Pomoc w obniżaniu lotu przed celem":"Descent assist near targets",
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
	"Wersja angielska obejmuje ustawienia i nawigację. Opisy i fabuła pozostają po polsku.":"English covers settings and navigation. Descriptions and story remain in Polish.",
	"Efekty wyłączone w zakładce Gra.":"Effects are off in the Game tab."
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
