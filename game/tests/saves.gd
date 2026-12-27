extends SceneTree

## Zawsze osobny katalog testowy, również bez flagi --test-profile.
const SaveSlots = preload("res://saves/SaveSlots.gd")
var failures = 0

func check(ok: bool, why: String) -> void:
	if not ok:
		failures += 1
		push_error(why)

func _initialize() -> void:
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
