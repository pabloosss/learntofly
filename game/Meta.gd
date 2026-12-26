extends RefCounted

## Postać, lokalny ekwipunek i wyprawy. Main zapisuje wynik całego lotu
## po wywołaniu settle. Otwieranie skrzynek i zmiany w warsztacie zapisujemy tu.

const INK = "#30363b"
const BLUE = "#32566d"
const TEAL = "#285c52"
const RED = "#a23f32"
const GREY = "#606c70"
const STATS = ["fuel", "speed", "lift", "power", "pay"]
const NAMES = ["Zapas paliwa", "Prędkość", "Siła nośna", "Siła uderzenia", "Zarobki z lotu"]
const SLOT_STATS = [1, 2, 0, 3]
const DROP_PERCENT = 2
const RELICS = [
	{"name":"Korek z beczki", "art":"soda", "bonus":0.25},
	{"name":"Pióro bociana", "art":"plane", "bonus":0.08},
	{"name":"Latawiec dziadka", "art":"kite", "bonus":0.10},
	{"name":"Sprężyna z traktora", "art":"spring", "bonus":0.12},
	{"name":"Złote jajo", "art":"star", "bonus":0.15}
]
const SKINS = [
	{"name":"Śnieżny", "shade":"#ffffff"},
	{"name":"Cytrynowy", "shade":"#ffdc76"},
	{"name":"Miętowy", "shade":"#82ecc5"},
	{"name":"Wrzosowy", "shade":"#c3a0ff"},
	{"name":"Błękitny", "shade":"#86d8ff"},
	{"name":"Malinowy", "shade":"#ff8baf"}
]
# Wspólny numer 7 określa rozmiar i podstawę na lodzie. Każdy mors ma własny rysunek.
const DATA = preload("res://Data.gd")
const BOSSES = [
	{"name":"Pan Wąs", "art_id":7, "x":DATA.OASIS + 1250, "h": 620, "power":220, "index":7, "biome":"Kry lodowe", "cash":600, "xp":60, "bp":0},
	{"name":"Baron Kieł", "art_id":8, "x":DATA.OASIS + 2650, "h": 600, "power":320, "index":7, "biome":"Fiordy", "cash":1150, "xp":115, "bp":0},
	{"name":"Król Lodowca", "art_id":9, "x":DATA.OASIS + 4100, "h": 560, "power":450, "index":7, "biome":"Lodowiec", "cash":2000, "xp":200, "bp":0}
]
const DAYS = [
	{"name":"Poczta lotnicza", "text":"Ukończ trzy loty.", "goal":3, "unit":"", "cash":1800},
	{"name":"Między chmurami", "text":"Osiągnij 90 m wysokości.", "goal":90, "unit":" m", "cash":1400},
	{"name":"Patrol wybrzeża", "text":"Pokonaj łącznie 8 km.", "goal":8000, "unit":" m", "cash":2200},
	{"name":"Latający kurnik", "text":"Leć przez co najmniej 15 s bez lądowania.", "goal":15, "unit":" s", "cash":1200},
	{"name":"Długi skok", "text":"Przeleć 3 km w jednym locie.", "goal":3000, "unit":" m", "cash":2000},
	{"name":"Paliwo na powrót", "text":"Przeleć 1,5 km z dopalaczem i zachowaj 25% paliwa.", "goal":1, "unit":"", "cash":2000}
]
const JOBS = [
	{"name":"Cicha przesyłka", "text":"Dwa razy przeleć 1,5 km bez założonego dopalacza.", "goal":2, "cash":4000},
	{"name":"Pogoda pod psem", "text":"Trzy razy osiągnij 80 m wysokości z parasolką.", "goal":3, "cash":4700},
	{"name":"Odwet na morsie", "text":"Pokonaj wybranego bossa z ładunkiem.", "goal":1, "cash":2800}
]

func setup(u) -> void:
	var s: Dictionary = u.s
	s.merge({"stats":[], "ench":{}, "hearts":0, "chests":0, "opened":0, "relics":[],
		"skins":[0], "skin":0, "loot":"", "calendar":{}, "contract":-1, "boss_id":-1,
		"jobs":[0,0,0], "kills":[0,0,0]})
	# Indeksy w zapisach JSON wracają również jako liczby zmiennoprzecinkowe.
	for key in ["hearts", "chests", "opened", "skin", "contract", "boss_id"]:
		s[key] = int(s[key])
	for key in ["stats", "jobs", "kills", "relics", "skins"]:
		s[key] = s[key].map(func(v): return int(v))
	for key in ["stats", "jobs", "kills"]:
		var size_needed = STATS.size() if key == "stats" else 3
		while s[key].size() < size_needed:
			s[key].append(0)
	for id in s.ench:
		s.ench[id] = maxi(0, int(s.ench[id]))
	if not 0 in s.skins:
		s.skins.append(0)
	if s.skin not in s.skins or s.skin < 0 or s.skin >= SKINS.size():
		s.skin = 0
	if s.contract < -1 or s.contract >= JOBS.size():
		s.contract = -1
	if s.boss_id < -1 or s.boss_id >= BOSSES.size():
		s.boss_id = -1
	_refresh_day(s)

func _refresh_day(s: Dictionary) -> void:
	var today = floori(Time.get_unix_time_from_system() / 86400.0)
	if int(s.calendar.get("day", -1)) != today:
		s.calendar = {"day":today, "progress":[0,0,0]}

func _daily_id(s: Dictionary, slot: int) -> int:
	return (int(s.calendar.day) + slot) % DAYS.size()

func _points(u) -> int:
	var left: int = u.level() - 1
	for value in u.s.stats:
		left -= int(value)
	return maxi(0, left)

func _stat(points: int) -> float:
	return 0.24 * (sqrt(1.0 + points / 20.0) - 1.0)

func _enchantment(rank: int) -> float:
	if rank <= 10:
		return 0.02 * rank
	return 0.20 + 0.24 * (sqrt(1.0 + (rank - 10) / 12.0) - 1.0)

func _cost(rank: int) -> int:
	var n = rank + 1
	return 500 * n * (n + 1)

func _empty(item: Dictionary) -> bool:
	return item.id in ["none_boost", "none_load"] or item.art == "none"

func _attribute(slot: int, item: Dictionary) -> int:
	match item.id:
		"parasol", "spring": return 2
		"can": return 0
	return SLOT_STATS[slot]

func effects(u) -> Dictionary:
	var out = {"fuel":1.0, "speed":1.0, "lift":1.0, "power":1.0, "pay":1.0, "shade":"#ffffff"}
	if u.duo != 0:
		return out
	out.shade = SKINS[u.s.skin].shade
	for i in range(STATS.size()):
		out[STATS[i]] += _stat(u.s.stats[i])
		if i in u.s.relics:
			out[STATS[i]] += float(RELICS[i].bonus)
	for slot in range(SLOT_STATS.size()):
		var item: Dictionary = u.gear(slot)
		if not _empty(item):
			out[STATS[_attribute(slot, item)]] += _enchantment(u.s.ench.get(item.id, 0))
	return out

func boss(u) -> Dictionary:
	var i: int = u.s.boss_id
	if u.s.act != 2 or u.duo != 0 or i < 0 or i >= BOSSES.size():
		return {}
	return BOSSES[i].duplicate()

func _progress(u, r: Dictionary, id: int, old: int) -> int:
	match id:
		0: return old + 1
		1: return maxi(old, floori(r.altitude))
		2: return old + floori(r.distance)
		3: return maxi(old, floori(r.duration))
		4: return maxi(old, floori(r.distance))
		5: return int(not _empty(u.gear(2)) and r.distance >= 1500 and r.fuel >= 0.25)
	return old

func _job_met(u, r: Dictionary, id: int) -> bool:
	match id:
		0: return _empty(u.gear(2)) and r.distance >= 1500
		1: return u.gear(3).id == "parasol" and r.altitude >= 80
		2: return u.gear(3).type == "ładunek" and r.boss and not boss(u).is_empty()
	return false

func settle(u, r: Dictionary) -> String:
	if u.duo != 0:
		return ""
	var s: Dictionary = u.s
	var rewards = PackedStringArray()
	if randi_range(1, 100) <= DROP_PERCENT:
		s.chests += 1
		rewards.append("Skrzynka w profilu!")
	if s.act == 2:
		_refresh_day(s)
		if r.boss and not boss(u).is_empty():
			s.kills[s.boss_id] += 1
			s.hearts += 1
			rewards.append("+1 serce")
		var daily: int = 0
		for i in range(3):
			var id = _daily_id(s, i)
			var d: Dictionary = DAYS[id]
			var old: int = s.calendar.progress[i]
			if old >= d.goal:
				continue
			var new_value: int = mini(d.goal, _progress(u, r, id, old))
			s.calendar.progress[i] = new_value
			if new_value >= d.goal:
				daily += d.cash
		if daily > 0:
			s.cash += daily
			rewards.append("Zadania +%s" % u.money(daily))
		var j: int = s.contract
		if j >= 0 and _job_met(u, r, j):
			s.jobs[j] += 1
			if s.jobs[j] >= JOBS[j].goal:
				s.cash += JOBS[j].cash
				s.jobs[j] = 0
				s.contract = -1
				rewards.append("Kontrakt +%s" % u.money(JOBS[j].cash))
	return "  ·  ".join(rewards)

func _commit(u, page: String, arg: int = 0) -> void:
	u.save_game()
	u.go(page, arg)

func _allocate(u, i: int, n: int) -> void:
	if _points(u) < n:
		u.note("Zdobądź kolejny poziom, aby dostać punkt.")
		return
	u.s.stats[i] += n
	_commit(u, "player")

func _refund(u) -> void:
	u.s.stats.fill(0)
	_commit(u, "player")

func _equip(u, i: int) -> void:
	if i in u.s.skins:
		u.s.skin = i
		_commit(u, "relics")

func _open(u) -> void:
	var s: Dictionary = u.s
	if s.chests <= 0:
		u.note("Skrzynkę możesz znaleźć po locie w kampanii.")
		return
	var pool = []
	for i in range(RELICS.size()):
		if not i in s.relics:
			pool.append(["relics", i, RELICS[i].name])
	for i in range(1, SKINS.size()):
		if not i in s.skins:
			pool.append(["skins", i, SKINS[i].name])
	s.chests -= 1
	s.opened += 1
	if pool.is_empty():
		s.cash += 3000
		s.loot = "Pełny zestaw! +%s" % u.money(3000)
	else:
		var drop: Array = pool.pick_random()
		s[drop[0]].append(drop[1])
		s.loot = ("Relikt • " if drop[0] == "relics" else "Skórka • ") + drop[2]
	_commit(u, "relics")
	u.note(s.loot)

func _toggle(u, key: String, i: int, page: String) -> void:
	if u.s.act == 2:
		u.s[key] = -1 if u.s[key] == i else i
		_commit(u, page)

func _improve(u, slot: int) -> void:
	if u.s.act != 2 or u.duo != 0:
		return
	var item: Dictionary = u.gear(slot)
	if _empty(item):
		return
	var old: int = u.s.ench.get(item.id, 0)
	var cost = _cost(old)
	if old >= 10 and u.s.hearts < 1:
		u.note("Potrzebujesz serca. Wybierz bossa w Ekspedycjach.")
		return
	if u.s.cash < cost:
		u.note("Brakuje %s." % u.money(cost - u.s.cash))
		return
	u.s.cash -= cost
	if old >= 10:
		u.s.hearts -= 1
	u.s.ench[item.id] = old + 1
	_commit(u, "enchant", slot)

func show_page(u, page: String, arg: int) -> void:
	if page == "player":
		_player(u)
	elif page == "relics":
		_inventory(u)
	elif u.s.act != 2:
		u.go("work")
	elif page == "enchant":
		_enchant(u, clampi(arg, 0, 3))
	else:
		_refresh_day(u.s)
		_expedition(u, page)

func _pct(value: float) -> String:
	return "+%s%%" % String.num(100.0 * value, 2).replace(".", ",")

# Kluczowe liczby pozostają w jednym wierszu także przy wysokim poziomie.
func _row(u, root, value: String, rect: Rect2, size: int = 32, font: String = "body", color: String = INK, align: String = "left") -> Label:
	var label: Label = u.txt(root, value, rect, size, font, color, align)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var face = label.get_theme_font("font")
	var width = face.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	if width > rect.size.x - 4.0:
		label.add_theme_font_size_override("font_size", maxi(14, floori(size * (rect.size.x - 4) / width)))
	label.size = rect.size
	label.position = rect.position
	return label

func _divider(p, y: float, left: float, right: float) -> void:
	var line = Node2D.new()
	p.add_child(line)
	line.draw.connect(func():
		line.draw_dashed_line(Vector2(left, y), Vector2(right, y + 1.5), Color("#495e655f"), 1.65, 6)
	)

func _page(u, title: String, back: String = "Warsztat", target: String = "work", index: int = 0):
	var p = u.paper(Rect2(41, 46, 795, 708), -1.1, "plain", "tape")
	_row(u, p, title, Rect2(44, 18, 535, 95), 77, "hand")
	u.btn(p, back, Rect2(590, 23, 182, 66), u.go.bind(target, index), 38, "back")
	return p

func _chest(root, pos: Vector2, factor: float, opened: bool = false) -> void:
	var art = Node2D.new()
	art.position = pos
	art.scale = Vector2.ONE * factor
	root.add_child(art)
	art.draw.connect(func():
		var ink = Color(INK)
		var gold = Color("#ffc66b")
		var base = PackedVector2Array([Vector2(7,38),Vector2(108,34),Vector2(104,88),Vector2(11,90),Vector2(7,38)])
		art.draw_colored_polygon(base, Color("#cf8755"))
		art.draw_polyline(base, ink, 3.2, true)
		art.draw_line(Vector2(10,70), Vector2(102,68), Color("#975235"), 2, true)
		art.draw_rect(Rect2(16, 40, 10, 48), Color("#f0b06d"))
		art.draw_rect(Rect2(87, 39, 9, 48), Color("#f0b06d"))
		if opened:
			art.draw_set_transform(Vector2(-4,-10), -0.07)
		var lid = PackedVector2Array([Vector2(3,27),Vector2(18,9),Vector2(98,6),Vector2(111,24),Vector2(111,45),Vector2(4,48),Vector2(3,27)])
		art.draw_colored_polygon(lid, Color("#efad67"))
		art.draw_polyline(lid, ink, 3.2, true)
		art.draw_line(Vector2(4,27),Vector2(109,24),ink,2,true)
		art.draw_line(Vector2(25,15),Vector2(80,13), Color("#ffe4a8"), 3, true)
		art.draw_rect(Rect2(44,34,25,26), gold)
		art.draw_rect(Rect2(44,34,25,26), ink, false, 2.4, true)
		art.draw_circle(Vector2(56,44), 4, ink)
		art.draw_line(Vector2(56,45), Vector2(56,54), ink, 4)
	)

func _player(u) -> void:
	var p = _page(u, "Karta pilota")
	var left = _points(u)
	var sums = effects(u)
	_row(u, p, "Wolne punkty", Rect2(47, 105, 212, 56), 37, "hand")
	_row(u, p, str(left), Rect2(246, 105, 100, 54), 46, "marker", TEAL)
	_row(u, p, "Każdy awans daje jeden punkt.", Rect2(355, 107, 390, 52), 27, "body", GREY, "right")
	for col in [["Cecha", 47, 192], ["Punkty", 241, 97], ["Z punktów", 341, 144], ["Łącznie", 489, 119]]:
		_row(u, p, col[0], Rect2(col[1], 173, col[2], 39), 25, "body", BLUE, "left" if col[1]==47 else "center")
	for i in range(STATS.size()):
		var y = 216 + i * 70
		_divider(p, y - 1, 44, 751)
		var n: int = u.s.stats[i]
		_row(u, p, NAMES[i], Rect2(46, y, 191, 66), 30)
		_row(u, p, str(n), Rect2(241, y, 97, 66), 34, "hand", INK, "center")
		_row(u, p, _pct(_stat(n)), Rect2(341, y, 144, 66), 28, "body", GREY, "center")
		_row(u, p, _pct(sums[STATS[i]] - 1.0), Rect2(489, y, 119, 66), 29, "body", TEAL, "center")
		u.btn(p, "+1", Rect2(620, y + 7, 58, 52), _allocate.bind(u, i, 1), 32, "buy" if left else "box")
		if left >= 5:
			u.btn(p, "+5", Rect2(688, y + 7, 62, 52), _allocate.bind(u, i, 5), 32, "buy")
	_divider(p, 567, 44, 751)
	u.txt(p, "Suma obejmuje punkty, relikty i ulepszenia założonego sprzętu.", Rect2(46, 579, 428, 89), 25, "body", BLUE)
	u.btn(p, "Rozdaj od nowa", Rect2(488, 598, 263, 65), _refund.bind(u), 33, "box")
	var card = u.paper(Rect2(875, 42, 359, 373), 3.1, "photo", "pin")
	u.pic(card, "bird1", Rect2(41, 26, 277, 176)).modulate = Color(sums.shade)
	_row(u, card, "Poziom %d" % u.level(), Rect2(15, 196, 329, 68), 50, "hand", INK, "center")
	var upper: int = 75 * u.level() * u.level()
	var lower: int = 75 * (u.level() - 1) * (u.level() - 1)
	u.bar(card, Rect2(31, 267, 295, 35), clampi(floori(10.0 * (u.s.xp - lower) / (upper - lower)), 0, 10))
	_row(u, card, "%s / %s EXP" % [u.num(u.s.xp), u.num(upper)], Rect2(22, 303, 315, 47), 28, "body", BLUE, "center")
	var note = u.paper(Rect2(876, 452, 362, 293), -2.7, "yellow", "tape")
	_chest(note, Vector2(24, 37), 0.81)
	_row(u, note, "Skrzynki   %d" % u.s.chests, Rect2(129, 40, 211, 60), 38, "hand")
	u.btn(note, "Skórki i relikty", Rect2(23, 127, 315, 63), u.go.bind("relics"), 36, "box")
	u.btn(note, "Otwórz skrzynkę" if u.s.chests > 0 else "Jak zdobyć skrzynkę?", Rect2(23, 200, 315, 64), _open.bind(u) if u.s.chests > 0 else u.go.bind("relics"), 34, "go" if u.s.chests > 0 else "text")

func _inventory(u) -> void:
	var p = _page(u, "Kolekcja", "Postać", "player")
	var s: Dictionary = u.s
	_row(u, p, "Skórki   %d/%d" % [s.skins.size(), SKINS.size()], Rect2(44, 102, 300, 45), 36, "hand", BLUE)
	_row(u, p, "Wybierz kolor upierzenia.", Rect2(369, 103, 383, 46), 26, "body", GREY, "right")
	for i in range(SKINS.size()):
		var x = 40 + i * 120
		var owned = i in s.skins
		var action = _equip.bind(u, i) if owned else u.note.bind("Ta skórka czeka w skrzynce.")
		var b = u.btn(p, "", Rect2(x, 158, 111, 121), action, 28, "active" if s.skin == i else "box")
		var bird = u.pic(b, "bird1", Rect2(10, 4, 91, 82))
		bird.modulate = Color(SKINS[i].shade)
		if not owned:
			bird.modulate.a = 0.47
		_row(u, b, SKINS[i].name, Rect2(4, 85, 103, 28), 22, "body", INK if owned else GREY, "center")
		if s.skin == i:
			u.pic(b, "check", Rect2(74, 3, 32, 32))
		elif not owned:
			_row(u, b, "?", Rect2(73, 1, 32, 39), 34, "marker", GREY, "center")
	_row(u, p, "Relikty   %d/%d" % [s.relics.size(), RELICS.size()], Rect2(44, 291, 298, 57), 38, "hand", BLUE)
	_row(u, p, "Każdy znaleziony relikt działa od razu.", Rect2(308, 292, 445, 55), 25, "body", GREY, "right")
	for i in range(RELICS.size()):
		var y = 357 + i * 62
		_divider(p, y, 44, 750)
		var owned = i in s.relics
		var relic: Dictionary = RELICS[i]
		var pic = u.pic(p, relic.art, Rect2(47, y + 6, 66, 50))
		if not owned:
			pic.modulate.a = 0.45
		_row(u, p, relic.name, Rect2(131, y, 220, 60), 29, "body", INK if owned else GREY)
		_row(u, p, NAMES[i] + " " + _pct(relic.bonus), Rect2(352, y, 251, 60), 26, "body", TEAL if owned else GREY)
		_row(u, p, "Działa" if owned else "Brak", Rect2(618, y, 122, 60), 29, "hand", TEAL if owned else GREY, "right")
	var card = u.paper(Rect2(879, 52, 358, 402), 2.8, "plain", "pin")
	_row(u, card, "Skrzynki   %d" % s.chests, Rect2(20, 33, 320, 68), 50, "hand", INK, "center")
	_chest(card, Vector2(106, 109), 1.28, s.chests == 0 and s.opened > 0)
	if s.chests > 0:
		u.btn(card, "Otwórz", Rect2(36, 250, 286, 75), _open.bind(u), 48, "go")
	else:
		_row(u, card, "Brak skrzynek", Rect2(19, 232, 320, 48), 33, "hand", GREY, "center")
		u.btn(card, "Lecimy!", Rect2(52, 282, 255, 67), u.start, 41, "go")
	_row(u, card, "Otwarto   %s" % u.num(s.opened), Rect2(22, 345, 315, 47), 24, "body", GREY, "center")
	var note = u.paper(Rect2(875, 486, 358, 263), -2.6, "yellow", "tape")
	_row(u, note, "Ostatni łup", Rect2(23, 17, 308, 48), 37, "hand", RED)
	_row(u, note, s.loot if s.loot else "Jeszcze nic.", Rect2(23, 67, 314, 47), 28, "body", INK)
	_divider(note, 122, 23, 331)
	var info = "Po locie w kampanii masz %d%% szans na skrzynkę. Znajdziesz w niej nową skórkę lub relikt." % DROP_PERCENT
	if s.opened >= 10:
		info = "Masz całą kolekcję! Kolejne skrzynki zawierają po %s." % u.money(3000)
	u.txt(note, info, Rect2(24, 132, 309, 111), 24, "body", BLUE)

func _enchant(u, slot: int) -> void:
	var p = _page(u, "Ulepszenia", "Katalog", "catalog", slot)
	var item: Dictionary = u.gear(slot)
	if _empty(item):
		u.txt(p, "Wybierz przedmiot w katalogu, a potem wróć po ulepszenie.", Rect2(80, 175, 630, 195), 37, "hand", INK, "center")
		u.btn(p, "Wybierz sprzęt", Rect2(202, 413, 390, 87), u.go.bind("catalog", slot), 42, "go")
		return
	var rank: int = u.s.ench.get(item.id, 0)
	var cost = _cost(rank)
	var need_heart = rank >= 10
	var missing = maxi(0, cost - int(u.s.cash))
	var can = missing == 0 and (not need_heart or u.s.hearts >= 1)
	u.gear_pic(p, item, Rect2(55, 152, 300, 203))
	_row(u, p, item.name, Rect2(375, 138, 380, 65), 48, "hand", BLUE)
	_row(u, p, "Poziom +%d" % rank, Rect2(375, 215, 370, 72), 53, "marker")
	u.bar(p, Rect2(375, 302, 345, 39), mini(rank, 10))
	_divider(p, 377, 46, 746)
	_row(u, p, NAMES[_attribute(slot, item)], Rect2(48, 390, 279, 57), 36, "hand")
	_row(u, p, "Teraz  %s" % _pct(_enchantment(rank)), Rect2(327, 390, 190, 57), 28, "body", GREY, "center")
	_row(u, p, "Po zmianie  %s" % _pct(_enchantment(rank + 1)), Rect2(518, 390, 222, 57), 28, "body", TEAL, "right")
	_divider(p, 465, 46, 746)
	var price = u.money(cost) + (" i 1 serce" if need_heart else "")
	_row(u, p, "Koszt", Rect2(48, 491, 153, 57), 38, "hand")
	_row(u, p, price, Rect2(207, 491, 532, 57), 36, "body", TEAL if can else RED, "right")
	var action = "Ulepsz na +%d" % (rank + 1)
	if missing > 0:
		action = "Brakuje %s" % u.money(missing)
	elif need_heart and u.s.hearts < 1:
		action = "Brakuje serca"
	u.btn(p, action, Rect2(159, 570, 481, 89), _improve.bind(u, slot), 41, "go" if can else "box")
	var card = u.paper(Rect2(882, 63, 343, 268), 3.2, "grid", "clip")
	_row(u, card, "Zapas na wyprawę", Rect2(29, 34, 288, 68), 40, "hand", BLUE)
	_row(u, card, u.money(u.s.cash), Rect2(31, 108, 282, 59), 42, "marker", TEAL)
	_row(u, card, "Serca   %s" % u.num(u.s.hearts), Rect2(30, 178, 277, 58), 34, "body", RED)
	var note = u.paper(Rect2(877, 360, 355, 362), -2.3, "yellow", "tape")
	_row(u, note, "Powyżej +10", Rect2(28, 27, 298, 58), 45, "hand", RED)
	u.txt(note, "Na każdy kolejny poziom wydasz też serce bossa. Ulepszenie zostaje na tym przedmiocie, nawet gdy odłożysz go na półkę.", Rect2(28, 92, 298, 167), 24, "body", INK)
	u.btn(note, "Wybierz bossa", Rect2(30, 270, 297, 65), u.go.bind("bosses"), 35, "box")

func _completed(s: Dictionary) -> int:
	var done = 0
	for i in range(3):
		if s.calendar.progress[i] >= DAYS[_daily_id(s, i)].goal:
			done += 1
	return done

func scale_label(s) -> String:
	var scale_dist = 1.0 if s.boss_id >= 0 else 1.0 + 0.1 * s.get("voyages", 0)
	return "×" + String.num(scale_dist, 1).replace(".", ",")

func _expedition(u, page: String) -> void:
	var p = _page(u, "Ekspedycje")
	var s: Dictionary = u.s
	var ids = ["expeditions", "tasks", "contracts", "bosses"]
	var titles = ["Trasa", "Na dziś", "Kontrakty", "Bossowie"]
	for i in range(4):
		u.btn(p, titles[i], Rect2(42 + 180 * i, 115, 171, 53), u.go.bind(ids[i]), 32, "active" if page == ids[i] else "box")
	var daily = "Zadania na dziś    %d/3" % _completed(s)
	var contract = "Brak kontraktu" if s.contract < 0 else JOBS[s.contract].name
	var foe = "Bez bossa" if s.boss_id < 0 else BOSSES[s.boss_id].name
	match page:
		"tasks":
			_row(u, p, "Wszystkie zadania są aktywne. Nowy zestaw o północy UTC.", Rect2(48, 177, 691, 42), 25, "body", GREY)
			_daily_rows(u, p)
		"contracts":
			_row(u, p, "Wybierz jedno zlecenie. Przy zmianie zachowasz dotychczasowy postęp.", Rect2(48, 177, 691, 42), 25, "body", GREY)
			_job_rows(u, p)
		"bosses":
			_row(u, p, "Każdy pokonany mors oddaje jedno serce. Możesz znów go wyzwać.", Rect2(48, 177, 691, 42), 25, "body", GREY)
			_boss_rows(u, p)
		_:
			_row(u, p, "Cel wyprawy", Rect2(47, 192, 230, 64), 38, "hand")
			var destination = "Biegun  •  %s m" % u.num(u.goal())
			if s.boss_id >= 0:
				destination = "%s  •  %s m" % [foe, u.num(BOSSES[s.boss_id].x)]
			_row(u, p, destination, Rect2(277, 190, 465, 65), 36, "body", BLUE, "right")
			_row(u, p, "Najdalszy lot", Rect2(47, 255, 227, 60), 38, "hand")
			_row(u, p, "%s m" % u.num(s.polar), Rect2(277, 254, 465, 60), 36, "body", TEAL, "right")
			_divider(p, 325, 47, 743)
			var rows = [
				["star", daily, "Nagrody odbierasz automatycznie po locie."],
				["shop", "Kontrakt", contract if s.contract >= 0 else "Wybierz przesyłkę albo specjalne zlecenie."],
				["cup", "Bossowie", foe if s.boss_id >= 0 else "Zdobądź serca na ulepszenia powyżej +10."]
			]
			for i in range(3):
				var b = u.btn(p, "", Rect2(44, 341 + 113*i, 702, 103), u.go.bind(ids[i+1]), 32, "box")
				u.pic(b, rows[i][0], Rect2(21, 21, 60, 60))
				_row(u, b, rows[i][1], Rect2(97, 3, 500, 48), 37, "hand")
				_row(u, b, rows[i][2], Rect2(98, 49, 490, 44), 25, "body", GREY)
				_row(u, b, "Otwórz", Rect2(589, 20, 99, 60), 29, "hand", BLUE, "center")
	var card = u.paper(Rect2(881, 48, 350, 405), 2.4, "plain", "pin")
	_row(u, card, "Najbliższy lot", Rect2(16, 25, 318, 64), 45, "hand", INK, "center")
	u.pic(card, "path", Rect2(55, 85, 241, 81))
	_row(u, card, daily, Rect2(26, 161, 299, 46), 27, "body", INK, "center")
	_row(u, card, contract, Rect2(26, 207, 299, 46), 28, "body", TEAL if s.contract >= 0 else GREY, "center")
	_row(u, card, foe, Rect2(26, 252, 299, 46), 28, "body", RED if s.boss_id >= 0 else GREY, "center")
	u.btn(card, "Lecimy!", Rect2(35, 306, 281, 81), u.start, 55, "go")
	var note = u.paper(Rect2(873, 487, 366, 260), -2.5, "yellow", "tape")
	if s.boss_id < 0:
		_row(u, note, "Skala mapy  " + scale_label(s), Rect2(25, 29, 314, 54), 37, "hand", BLUE)
		var message = "Skala działa za oazą (%s m). Każdy lot bez bossa na co najmniej 3 000 m zwiększa ją o 0,1." % u.num(DATA.OASIS)
		u.txt(note, message, Rect2(26, 87, 313, 151), 24, "body", INK)
	else:
		_row(u, note, "Serca   %s" % u.num(s.hearts), Rect2(24, 21, 315, 57), 38, "hand", RED)
		u.txt(note, "Miń oazę i leć do morsa. Z bossem skala wynosi ×1 i nie rośnie.", Rect2(25, 73, 316, 112), 23, "body", INK)
		u.btn(note, "Zdejmij bossa", Rect2(35, 187, 293, 56), _toggle.bind(u, "boss_id", s.boss_id, page), 30, "box")

func _daily_rows(u, p) -> void:
	for i in range(3):
		var y = 235 + 148 * i
		var d: Dictionary = DAYS[_daily_id(u.s, i)]
		var n: int = u.s.calendar.progress[i]
		var done = n >= d.goal
		_divider(p, y, 44, 745)
		_row(u, p, d.name, Rect2(47, y + 6, 412, 49), 36, "hand")
		_row(u, p, ("Wypłacono " if done else "+") + u.money(d.cash), Rect2(462, y + 7, 276, 47), 27, "body", TEAL if done else BLUE, "right")
		_row(u, p, d.text, Rect2(47, y + 51, 694, 43), 26)
		u.bar(p, Rect2(46, y + 98, 434, 34), floori(10.0 * n / d.goal))
		_row(u, p, "%s / %s%s" % [u.num(n), u.num(d.goal), d.unit], Rect2(486, y + 92, 250, 45), 26, "body", TEAL if done else GREY, "right")

func _job_rows(u, p) -> void:
	for i in range(JOBS.size()):
		var job: Dictionary = JOBS[i]
		var y = 235 + 148 * i
		var selected = u.s.contract == i
		_divider(p, y, 44, 745)
		_row(u, p, job.name, Rect2(47, y + 5, 400, 50), 36, "hand", TEAL if selected else INK)
		_row(u, p, "+%s" % u.money(job.cash), Rect2(453, y + 7, 285, 47), 28, "body", BLUE, "right")
		u.txt(p, job.text, Rect2(47, y + 53, 444, 75), 25, "body", INK)
		_row(u, p, "%d/%d" % [u.s.jobs[i], job.goal], Rect2(495, y + 52, 74, 72), 28, "body", TEAL, "center")
		u.btn(p, "Wstrzymaj" if selected else "Przyjmij", Rect2(577, y + 59, 166, 59), _toggle.bind(u, "contract", i, "contracts"), 30, "active" if selected else "box")

func _boss_rows(u, p) -> void:
	for i in range(BOSSES.size()):
		var b: Dictionary = BOSSES[i]
		var y = 235 + 148 * i
		var selected = u.s.boss_id == i
		_divider(p, y, 44, 745)
		u.pic(p, "foe%d"%b.art_id, Rect2(45, y + 2, 44, 52))
		_row(u, p, b.name, Rect2(98, y + 7, 250, 48), 37, "hand", RED if selected else INK)
		_row(u, p, "Wygrane   %s" % u.num(u.s.kills[i]), Rect2(351, y + 7, 236, 48), 25, "body", GREY)
		_row(u, p, "%s m  •  wysokość %d m  •  siła %d" % [u.num(b.x), b.h, b.power], Rect2(47, y + 52, 486, 39), 25)
		_row(u, p, "+%s   +%d EXP   +1 serce" % [u.money(b.cash), b.xp], Rect2(47, y + 93, 486, 40), 25, "body", TEAL)
		u.btn(p, "Zdejmij" if selected else "Wyzwij", Rect2(565, y + 46, 176, 65), _toggle.bind(u, "boss_id", i, "bosses"), 31, "active" if selected else "box")
