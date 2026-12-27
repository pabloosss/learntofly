extends RefCounted

## Postać, lokalny ekwipunek i wyprawy. Main zapisuje wynik całego lotu
## po wywołaniu settle. Otwieranie skrzynek i zmiany w warsztacie zapisujemy tu.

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
	refresh_day(s)

func refresh_day(s: Dictionary) -> void:
	var today = floori(Time.get_unix_time_from_system() / 86400.0)
	if int(s.calendar.get("day", -1)) != today or not s.calendar.has("progress"):
		s.calendar = {"day":today, "progress":[0,0,0]}

func daily_id(s: Dictionary, slot: int) -> int:
	return (int(s.calendar.day) + slot) % DAYS.size()

func unspent_points(u) -> int:
	var left: int = u.level() - 1
	for value in u.s.stats:
		left -= int(value)
	return maxi(0, left)

func stat_bonus(points: int) -> float:
	return 0.24 * (sqrt(1.0 + points / 20.0) - 1.0)

func enchantment(rank: int) -> float:
	if rank <= 10:
		return 0.02 * rank
	return 0.20 + 0.24 * (sqrt(1.0 + (rank - 10) / 12.0) - 1.0)

func enchantment_cost(rank: int) -> int:
	var n = rank + 1
	return 500 * n * (n + 1)

func empty_slot(item: Dictionary) -> bool:
	return item.id in ["none_boost", "none_load"] or item.art == "none"

func attribute(slot: int, item: Dictionary) -> int:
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
		out[STATS[i]] += stat_bonus(u.s.stats[i])
		if i in u.s.relics:
			out[STATS[i]] += float(RELICS[i].bonus)
	for slot in range(SLOT_STATS.size()):
		var item: Dictionary = u.gear(slot)
		if not empty_slot(item):
			out[STATS[attribute(slot, item)]] += enchantment(u.s.ench.get(item.id, 0))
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
		5: return int(not empty_slot(u.gear(2)) and r.distance >= 1500 and r.fuel >= 0.25)
	return old

func _job_met(u, r: Dictionary, id: int) -> bool:
	match id:
		0: return empty_slot(u.gear(2)) and r.distance >= 1500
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
		refresh_day(s)
		if r.boss and not boss(u).is_empty():
			s.kills[s.boss_id] += 1
			s.hearts += 1
			rewards.append("+1 serce")
		var daily: int = 0
		for i in range(3):
			var id = daily_id(s, i)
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

func allocate(u, i: int, n: int) -> void:
	if unspent_points(u) < n:
		u.note("Zdobądź kolejny poziom, aby dostać punkt.")
		return
	u.s.stats[i] += n
	_commit(u, "player")

func refund(u) -> void:
	u.s.stats.fill(0)
	_commit(u, "player")

func equip_skin(u, i: int) -> void:
	if i in u.s.skins:
		u.s.skin = i
		_commit(u, "relics")

func open_chest(u) -> void:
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

func toggle_selection(u, key: String, i: int, page: String) -> void:
	if u.s.act == 2:
		u.s[key] = -1 if u.s[key] == i else i
		_commit(u, page)

func improve(u, slot: int) -> void:
	if u.s.act != 2 or u.duo != 0:
		return
	var item: Dictionary = u.gear(slot)
	if empty_slot(item):
		return
	var old: int = u.s.ench.get(item.id, 0)
	var cost = enchantment_cost(old)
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

func completed(s: Dictionary) -> int:
	var done = 0
	for i in range(3):
		if s.calendar.progress[i] >= DAYS[daily_id(s, i)].goal:
			done += 1
	return done

func scale_label(s) -> String:
	var scale_dist = 1.0 if s.boss_id >= 0 else 1.0 + 0.1 * s.get("voyages", 0)
	return "×" + String.num(scale_dist, 1).replace(".", ",")
