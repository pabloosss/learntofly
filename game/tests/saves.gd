extends SceneTree

## Zawsze osobny katalog testowy, również bez flagi --test-profile.
const Loot = preload("res://progression/Loot.gd")
const SaveSlots = preload("res://saves/SaveSlots.gd")
var failures = 0

func check(ok: bool, why: String) -> void:
	if not ok:
		failures += 1
		push_error(why)

func _inventory() -> void:
	var state = SaveSlots.initial()
	state.merge({"chests":1, "opened":0, "hearts":0, "relics":[], "skins":[0], "skin":0})
	Loot.setup(state)
	Loot.unseal(state, "b0")
	var bag = state.closet
	check(SaveSlots.valid(state), "Pełny profil v35")
	var opening = bag.history[0]
	var relic = opening.prizes[0]
	opening.source = "b1"
	check(not SaveSlots.valid(state), "Historia zawiera niepasującą kolekcję")
	opening.source = "b0"
	var rank = opening.rank
	opening.rank = (rank + 1) % 6
	check(not SaveSlots.valid(state), "Błędna ranga w historii")
	opening.rank = rank
	opening.new_items = ["heart"]
	check(not SaveSlots.valid(state), "Nieprawidłowa lista nowości")
	opening.new_items = [relic]
	bag.bound[relic] = 2
	check(not SaveSlots.valid(state), "Więcej przypisanych sztuk niż posiadanych")
	bag.bound[relic] = 1
	bag.drops = {"day":1, "ms":1799999, "taken":1}
	check(not SaveSlots.valid(state), "Nagroda przed osiągnięciem progu")
	bag.drops = {"day":1, "ms":1800000, "taken":0}
	check(SaveSlots.valid(state), "Osiągnięty próg oczekujący na ponowienie zapisu")
	bag.drops = {"day":1, "ms":10800000, "taken":5}
	check(SaveSlots.valid(state), "Komplet nagród")

func _initialize() -> void:
	_inventory()
	var folder = "user://qa-slots-%s-%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	if DirAccess.make_dir_absolute(folder) != OK:
		push_error("Nie można utworzyć katalogu testowego")
		quit(1)
		return
	var slots = SaveSlots.new(folder)
	for i in 3:
		check(slots.inspect(i).is_empty(), "Pusty zapis %d" % i)
		var fresh = SaveSlots.initial()
		fresh.cash = 100 + i
		check(slots.write(i, fresh, false) == "", "Założenie zapisu %d" % i)
		check(slots.inspect(i).data == fresh, "Odczyt zapisu %d" % i)
	var oversized = slots.inspect(0).data
	oversized.custom = PackedByteArray()
	oversized.custom.resize(SaveSlots.MAX_BYTES)
	check(not slots.write(0, oversized, false).is_empty(), "Zapis powyżej limitu odczytu")
	check(not slots.inspect(0).backup, "Zbyt duży plik obrócił kopię zapasową")
	var old = slots.inspect(0).data
	for key in ["perks", "journey", "trials", "damage", "ramp_angle"]:
		old.erase(key)
	old["custom_field"] = ["v1", 1999]
	check(slots.write(0, old, false) == "", "Zapis starszego profilu")
	var current = slots.inspect(0)
	check(current.data == old and not current.backup, "Odczyt starszej wersji v1")
	var invalid = old.duplicate(true)
	invalid.best[0] = "uszkodzone"
	check(not SaveSlots.valid(invalid), "Uszkodzony rekord przepuszczony do warsztatu")
	var path = folder.path_join("kurczak-v1.sav")
	var stream = FileAccess.open(path, FileAccess.WRITE)
	stream.store_var(invalid, false)
	stream.close()
	var copy = slots.inspect(0)
	check(copy.backup and copy.data.cash == 100, "Brak odczytu kopii po błędzie wewnątrz słownika")
	copy.data.cash = 909
	check(slots.write(0, copy.data, true) == "", "Zapis po odzyskaniu")
	check(FileAccess.file_exists(path + ".invalid"), "Uszkodzony plik nie został odłożony")
	check(slots.inspect(0).data.cash == 909 and not slots.inspect(0).backup, "Odzyskany zapis główny")
	stream = FileAccess.open(path, FileAccess.WRITE)
	stream.store_32(800000)
	stream.store_8(0)
	stream.close()
	check(slots.inspect(0).data.cash == 100, "Nadpisanie dobrej kopii uszkodzonym plikiem")
	check(DirAccess.remove_absolute(path + ".bak") == OK, "Usunięcie kopii testowej")
	check(slots.inspect(0).get("damaged",false), "Uszkodzony zapis widnieje jako wolne miejsce")
	for i in [1,2]:
		check(slots.inspect(i).data.cash == 100 + i, "Zmiana innego zapisu")
		for day in [2,3,4]:
			var state = slots.inspect(i).data
			state.day = day
			check(slots.write(i, state, false) == "", "Obrót kopii zapasowej")
		var file = folder.path_join("kurczak-v1-%d.sav" % (i+1))
		check(DirAccess.remove_absolute(file) == OK, "Usuwanie pliku testowego")
		check(slots.inspect(i).data.day == 3, "Kopia powinna zachować poprzedni dzień")
	var location = DirAccess.open(folder)
	for file in location.get_files():
		location.remove(file)
	check(DirAccess.remove_absolute(folder) == OK, "Usunięcie katalogu testowego")
	if not failures:
		print("PASS  •  trzy zapisy v1, zgodność starszego profilu, uszkodzenia i rotacja kopii")
	quit(1 if failures else 0)
