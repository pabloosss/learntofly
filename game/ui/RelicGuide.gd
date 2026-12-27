extends RefCounted

## Opisujemy efekt w kampanii. Wartości zawsze pochodzą z danego egzemplarza
## katalogowego, a filtry rozróżniają premię do lotu i wypłatę za ten lot.
const CATEGORIES = ["Lot", "Napęd", "Uderzenie", "Zarobki"]

static func category(item: Dictionary) -> String:
	match item.get("stat", ""):
		"speed", "lift", "drag", "gravity", "bounce":return CATEGORIES[0]
		"fuel", "thrust":return CATEGORIES[1]
		"power":return CATEGORIES[2]
		"pay", "alt", "flip", "hit", "dry", "reserve", "skip", "record":return CATEGORIES[3]
	return ""

static func headline(item: Dictionary) -> String:
	var n = item.get("value", 0)
	match item.get("stat", ""):
		"speed":return "Prędkość +%d%%" % n
		"lift":return "Nośność +%d%%" % n
		"drag":return "Opór powietrza −%d%%" % n
		"gravity":return "Grawitacja −%d%%" % n
		"bounce":return "+%d odbicie od wody" % n
		"fuel":return "Zapas paliwa +%d%%" % n
		"thrust":return "Ciąg dopalacza +%d%%" % n
		"power":return "Siła uderzenia +%d%%" % n
		"pay":return "Zarobki z lotu +%d%%" % n
		"alt":return "+%d $ za 100 m wysokości" % n
		"flip":return "+%d $ za obrót 360°" % n
		"hit":return "+%d $ za pokonany cel" % n
		"dry":return "+%d $ za lot bez dopalacza" % n
		"reserve":return "+%d $ za oszczędny lot" % n
		"skip":return "+%d $ za odbicie od wody" % n
		"record":return "+%d $ za rekord dystansu" % n
	return item.get("desc", "")

static func detail(item: Dictionary) -> String:
	var n = item.get("value", 0)
	match item.get("stat", ""):
		"speed":return "Szybciej zjeżdżasz z rampy. Czerwone pole na liczniku zaczyna się przy wyższej prędkości."
		"lift":return "W szybowcu wolniej tracisz wysokość. W śmigłowcu wirnik dłużej pracuje z pełną mocą."
		"drag":return "Powietrze słabiej hamuje maszynę, więc po wyłączeniu dopalacza dłużej utrzymasz prędkość."
		"gravity":return "Grawitacja słabiej ściąga maszynę w dół. Masz więcej czasu na wyrównanie lotu."
		"bounce":return "Możesz odbić się od wody 4 razy zamiast 3. Leć szybko, niemal równolegle do tafli."
		"fuel":return "Dopalacz ma więcej paliwa. W śmigłowcu także wirnik dłużej pracuje z pełną mocą."
		"thrust":return "Gdy uruchomisz dopalacz, mocniej rozpędzi maszynę w kierunku, w którym celujesz."
		"power":return "Przy tej samej prędkości i masie mocniej uderzasz w cel. Łatwiej go rozbić."
		"pay":return "Dostajesz więcej za dystans, wysokość, czas i prędkość. Nagrody za cele pozostają bez zmian."
		"alt":return "Liczy się najwyższy punkt lotu. Za 350 m dostaniesz %d $ premii." % (3 * n)
		"flip":return "Wykonaj pełny obrót w jedną stronę. Dwa obroty w jednym locie dają %d $." % (2 * n)
		"hit":return "Rozbij cel w kampanii lub pokonaj morsa. Powracające przeszkody nie dają premii."
		"dry":return "Pokonaj co najmniej 500 m. Przez cały lot ani razu nie używaj dopalacza."
		"reserve":return "Załóż dopalacz, przeleć co najmniej 1 km i zakończ lot z zapasem co najmniej 25% paliwa."
		"skip":return "Liczy się każde odbicie od tafli. Za trzy odbicia w jednym locie dostaniesz %d $." % (3 * n)
		"record":return "Zakończ lot z lepszym wynikiem niż twój rekord dystansu w tym akcie. Premia raz na lot."
	return item.get("desc", "")
