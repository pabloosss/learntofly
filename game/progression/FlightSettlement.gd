extends RefCounted

## Jedno rozliczenie na jeden start. Wynik nie zależy od tego, ile razy
## gracz otworzy raport ani czy pominie animację przybycia do oazy.
const Acts = preload("res://progression/Acts.gd")
const Loot = preload("res://progression/Loot.gd")
const PilotMemory = preload("res://progression/PilotMemory.gd")
const World = preload("res://world/World.gd")
const Enemies = preload("res://enemies/Enemies.gd")
const STATS = ["distance", "altitude", "duration", "speed"]

var victories := []
var _initial_stock: Dictionary

func _init(state: Dictionary) -> void:
	# Skrzynki mogą wpaść w trakcie lotu lub podczas końcowego rozliczenia.
	_initial_stock = state.closet.stock.duplicate()

func _flight_boxes(s: Dictionary, r: Dictionary) -> void:
	r.box_drops = {}
	for id in Loot.items(2):
		var gained = Loot.count(s, id) - _initial_stock.get(id, 0)
		if gained > 0:r.box_drops[id] = gained

func mode(u, r: Dictionary) -> void:
	u.modes.settle(u, r)
	if u.modes.mode in ["arcade", "classic"]:
		var medals = u.s.badges.size()
		u.progress.mode_award(u.s, r)
		Loot.milestone(u.s, medals, u.s.trials.size())
	_flight_boxes(u.s, r)

func campaign(u, r: Dictionary) -> String:
	var s: Dictionary = u.s
	var prev_level = u.level()
	var old_stars = Acts.earned(s)
	var prestige = Acts.prestige(s)
	var had_boss = not u.meta.boss(u).is_empty()
	_record_progress(u, r)
	u._award(r)
	PilotMemory.record(s, r, u.sim.f.contact, victories)
	s.day += 1
	s.cash += r.cash
	s.xp += r.xp
	s.bp += r.bp
	var before = s.cash
	var extra = u.meta.settle(u, r)
	if u.platform.official():
		var ticket = u.platform.participation_ticket()
		if ticket and Loot.event(s, "tournament-" + ticket, true):
			extra += "   •   Złota skrzynka za udział"
	_flight_boxes(s, r)
	_remember(u, r)
	r.cash += s.cash - before
	if u.level() > prev_level:
		extra += "   Nowy poziom %d! Rozdaj punkty w zakładce Pilot." % u.level()
	if r.won:
		if s.act == 1:s.oasis_done = true
		else:s.finished = true
		s.epilogue = true
	var stars = Acts.earned(s) - old_stars
	if stars > 0:r.unlocks.append("Gwiazdki bazy  +%d" % stars)
	if Acts.prestige(s) > prestige:r.unlocks.append("Prestiż  %d" % Acts.prestige(s))
	if not r.message:r.message = _tip(u, r, had_boss)
	return extra.strip_edges()

func _record_progress(u, r: Dictionary) -> void:
	var s: Dictionary = u.s
	if s.act == 1:
		s.record = maxf(s.record, r.distance)
		if r.hits > 0:s.damage = 0
		s.damage += r.damage
		s.cleared = mini(u.foes.size(), s.cleared + r.hits)
	else:
		s.polar = maxf(s.polar, r.distance)
		# Mors z polowania nie należy do celów trasy.
		if not r.boss:
			if r.hits > 0:s.south_damage = 0
			s.south_damage = s.get("south_damage", 0) + r.damage
			s.south = mini(Enemies.POLAR.size(), s.get("south", 0) + r.hits)
		u.research.settle(s, r)
		if s.finished:r.won = false
	for i in STATS.size():
		s.best[i] = maxf(s.best[i], r[STATS[i]])

func _remember(u, r: Dictionary) -> void:
	var s: Dictionary = u.s
	var equipment_names = []
	for i in 4:equipment_names.append(u.gear(i).name)
	var book = s.closet.records
	var key = str(s.act)
	var weekly = "week" + key
	var week = Loot.week()
	var boss_total = s.cleared + s.get("south", 0) + int(s.kills[0] + s.kills[1] + s.kills[2])
	var row = {
		"distance":r.distance, "altitude":r.altitude, "speed":r.speed, "days":r.day,
		"bosses":boss_total, "skin":s.closet.wear, "week":week, "gear":equipment_names
	}
	if r.distance > 0 and r.new_record:book[key] = row
	if r.distance > 0 and (book.get(weekly, {}).get("week", -1) != week or r.distance > book[weekly].distance):
		book[weekly] = row
	u.platform.submit(s.act, row)

func _tip(u, r: Dictionary, had_boss: bool) -> String:
	if r.altitude >= World.SPACE_HEIGHT:
		return "W kosmosie! Najwyższy punkt lotu to %s m." % u.num(r.altitude)
	var s: Dictionary = u.s
	if s.act == 2:
		if had_boss:return "Obniż lot przed morsem. Zwiększ siłę, zakładając ładunek."
		if s.finished:return "Wolny lot  •  Rekord %s m  •  Prestiż %d/3" % [u.num(s.polar), Acts.prestige(s)]
		return "W drzewku wybierz moduł, zbadaj go za PN i kup za pieniądze."
	if s.day == 2 and s.cash >= 25:
		return "Kup dłuższą rampę. Krótko stuknij A, żeby unieść dziób. Przytrzymaj, żeby zrobić obrót."
	return "Ustaw niewielki kąt, puść klawisz i szybuj. Dopalacz przedłuży lot."
