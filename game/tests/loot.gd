extends SceneTree

## Stan lokalny i powtarzalne losowania, bez konta platformy ani plików gracza.
const Loot = preload("res://progression/Loot.gd")
const Slots = preload("res://saves/SaveSlots.gd")
const Daily = preload("res://progression/DailyDrops.gd")
const Services = preload("res://platform/Services.gd")

class Pilot:
	var s: Dictionary
	var can_save = false
	var notices = []

	func save_game() -> bool:
		return can_save

	func drop_notice(id, index):
		notices.append([id,index])

var failures = 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func fresh() -> Dictionary:
	var s = Slots.initial()
	s.merge({"chests":0, "opened":0, "hearts":0, "relics":[], "skins":[0], "skin":0})
	Loot.setup(s)
	return s

func migration() -> void:
	var s = Slots.initial()
	s.merge({"chests":3, "opened":11, "hearts":1, "relics":[0,3,4], "skins":[0,2], "skin":2})
	check(Slots.valid(s), "Starszy zapis bez szafki")
	Loot.setup(s)
	check(s.closet.active == ["r04","r33","r42"] and s.closet.wear == "c2", "Migracja wyposażenia")
	check(Loot.bound(s,"b0") == 3 and s.chests == 3 and s.opened == 11, "Migracja skrzynek")
	var expected = s.duplicate(true)
	s.closet.erase("bound")
	check(Slots.valid(s), "Zapis v30 bez informacji o pochodzeniu przedmiotów")
	Loot.setup(s)
	Loot.setup(s)
	check(s == expected, "Dwukrotna migracja powiela przedmioty lub zmienia ich pochodzenie")

func odds() -> void:
	# Wszystkie przedziały z dokumentacji, bez tolerancji statystycznej.
	var tables = {
		"wood":[5000,3000,1400,500,90,10],
		"silver":[3000,3400,2400,1000,180,20],
		"gold":[1500,2500,3500,2000,450,50],
		"extra":[60,30,9,1,9900],
	}
	for id in tables:
		var table = Loot.EXTRA if id == "extra" else Loot.weights(id)
		var counts = [0,0,0,0,0] if id == "extra" else [0,0,0,0,0,0]
		for ticket in range(1,10001):
			counts[Loot.ticket_rank(table,ticket)] += 1
		check(counts == tables[id], "Rozkład losów dla " + id)
	check(Loot.weights("festive") == tables.gold and Loot.weights("b7") == tables.wood, "Tabele sezonu i v30")
	check(Loot.odds("wood",0,7) == "≈ 7,14286%" and Loot.odds("silver",9) == "0,01%", "Szanse w ofercie")

func opening() -> void:
	var s = fresh()
	var service = Services.new()
	var order = service.quote("silver", 5)
	var bad = order.duplicate()
	bad.amount = 0
	check(not service.simulate(s,bad) and s.chests == 0, "Zmodyfikowana oferta")
	check(service.simulate(s,order) and s.chests == 5, "Lokalny pakiet pięciu skrzynek")
	Loot.reward(s, "silver")
	var first = Loot.unseal(s, "silver")
	check(first.bound and Loot.bound(s,first.prizes[0]) == 1, "Pierwsza sztuka z mieszanego stosu")
	check(not Loot.unseal(s,"silver").bound, "Niewłaściwe przypisanie drugiej sztuki")
	for id in Loot.items(2):
		Loot.grant(s, id)
		var result = Loot.unseal(s, id)
		check(Loot.info(result.prizes[0]).rank == result.rank, "Ranga nagrody za " + id)
		for prize in result.prizes:
			check(prize in Loot.pool(id), "Nagroda spoza zestawu " + id)
		result.prizes.clear()
		check(not s.closet.history[0].prizes.is_empty(), "Animacja zmienia zapisaną historię")
	check(s.opened == 14 and s.chests == 4, "Zużycie dokładnie jednej skrzynki na otwarcie")
	check(s.closet.history.size() == 8 and s.closet.history[0].source == "b7", "Historia ostatnich otwarć")
	check(Slots.valid(bytes_to_var(var_to_bytes(s))), "Zapis po otwarciu skrzynek")
	var before = s.duplicate(true)
	check(Loot.unseal(s,"b7").is_empty() and s == before, "Otwarcie pustego stosu")

func forging() -> void:
	var s = fresh()
	Loot.grant(s, "r04", 10)
	check(0 in s.relics, "Brak nowego reliktu w polu zgodności v1")
	Loot.toggle(s,"r04")
	Loot.grant(s, "r03", 10)
	Loot.grant(s, "r05", 10)
	var before = s.duplicate(true)
	for picks in [{"r04":10}, {"r03":9}, {"r03":8,"r04":2}, {"r05":10}, {"r03":10.0}]:
		check(Loot.melt(s,picks).is_empty() and s == before, "Nieprawidłowy przetop zmienił szafkę")
	Loot.reward(s, "r04")
	var result = Loot.melt(s, {"r04":10})
	check(result.bound and Loot.count(s,"r04") == 1 and Loot.equipped(s,"r04"), "Ochrona aktywnej sztuki")
	var wins = 0
	seed(154)
	var expected = randi()
	seed(154)
	for i in 64:
		Loot.grant(s, "r00", 10, true, true)
		var draw = Loot.melt(s, {"r00":10})
		check(Loot.count(s,"r00") == 0 and draw.rank == 1, "Rozliczenie pieca")
		if not draw.prizes.is_empty():
			var prize = draw.prizes[0]
			wins += 1
			check(Loot.info(prize).rank == 1 and Loot.bound(s,prize) > 0, "Ranga i pochodzenie wyniku pieca")
	check(wins > 0 and wins < 64, "Oba wyniki przetapiania")
	check(randi() == expected, "Piec korzysta z globalnego generatora gry")

func daily() -> void:
	var pilot = Pilot.new()
	pilot.s = fresh()
	var timer = Daily.new()
	timer.random.seed = 35
	var today = 1000000  # Stała doba testowa niezależna od północy UTC.
	Daily.progress(pilot.s, today)
	timer._add(pilot,60000)
	check(timer.checkpoint == 60000, "Błąd zapisu wyczyścił czas oczekujący na utrwalenie")
	timer.blocked_until = 0
	timer._add(pilot,29 * 60000)
	check(pilot.s.chests == 0 and pilot.s.closet.drops.taken == 0 and pilot.notices.is_empty(), "Nieutrwalona nagroda")
	check(pilot.s.closet.drops.ms == 30 * 60000, "Utrata czasu przy cofnięciu nagrody")
	pilot.can_save = true
	timer.blocked_until = 0
	timer._add(pilot,1)
	check(pilot.s.chests == 1 and timer.checkpoint == 0, "Ponowienie pierwszej nagrody")
	for minute in [60,90,120,180]:
		var d = pilot.s.closet.drops
		var previous = d.taken
		timer._add(pilot, minute * 60000 - d.ms - 1)
		check(d.taken == previous and Daily.remaining(d) == "00:01", "Sekunda przed progiem %d" % minute)
		timer._add(pilot,1)
		check(d.taken == previous + 1 and pilot.s.chests == d.taken, "Próg %d" % minute)
	timer._add(pilot,60000)
	check(pilot.notices.size() == 5 and pilot.s.chests == 5 and Slots.valid(pilot.s), "Pięć nagród dziennie")
	check(Daily.progress(pilot.s, today - 1).taken == 5, "Cofnięcie daty odnawia nagrody")
	check(Daily.progress(pilot.s, today + 1).ms == 0, "Brak resetu dobowego")
	var kinds = {"wood":0, "silver":0, "gold":0}
	for ticket in 100:
		kinds[Daily.kind(ticket)] += 1
	check(kinds == {"wood":60, "silver":30, "gold":10}, "Szanse nagród za czas gry")

func _initialize() -> void:
	Loot._rewards.seed = 35
	migration()
	odds()
	opening()
	forging()
	daily()
	if not failures:
		print("PASS  •  migracja szafki, szanse, skrzynki, piec i czas aktywnej gry")
	quit(1 if failures else 0)
