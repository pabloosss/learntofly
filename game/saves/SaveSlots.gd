extends RefCounted

const InventorySchema = preload("res://saves/InventorySchema.gd")
const Polar = preload("res://progression/PolarGear.gd")
const Catalog = preload("res://progression/Catalog.gd")
const Enemies = preload("res://enemies/Enemies.gd")

## Trzy niezależne zapisy v1. Odczyt podglądu nie zmienia aktywnej gry.
const NAMES = ["kurczak-v1.sav", "kurczak-v1-2.sav", "kurczak-v1-3.sav"]
const MAX_BYTES = 4000000

var directory: String

func _init(folder: String = "user://") -> void:
	directory = folder

static func initial() -> Dictionary:
	return {"version":1,"act":1,"day":1,"cash":0,"xp":0,"bp":0,"cleared":0,"damage":0,"south":0,"south_damage":0,"record":0.0,
		"polar":0.0,"best":[0,0,0,0],"levels":[0,0,0],"gear":[0,0,0,0],"bonus":[],"badges":[],
		"perks":[0,0,0,0,0,0,0,0,0,0,0,0],"journey":{},"trials":[],"ramp_angle":0.0,
		"owned":["plank","napkin","none_boost","none_load"],"voyages":0,"motion":true,"audio":true,
		"skip":false,"assist":true,"started":false,"finished":false,"epilogue":false}

static func _valid_kit(data: Dictionary, polar:bool=false) -> bool:
	var kit = Polar.KIT if polar else Catalog.KIT
	if not data.get("gear") is Array or not data.get("levels") is Array:
		return false
	if data.gear.size() != Catalog.KIT.size() or data.levels.size() != Catalog.COSTS.size():
		return false
	for i in data.gear.size():
		var item = data.gear[i]
		if not item is int or item < 0 or item >= kit[i].size():
			return false
	for i in data.levels.size():
		var level = data.levels[i]
		if not level is int or level < 0 or level > Catalog.COSTS[i].size():
			return false
	return true

static func _number(value) -> bool:
	return value is int or (value is float and is_finite(value))

static func _numbers(values) -> bool:
	if not values is Array:
		return false
	for value in values:
		if not _number(value):
			return false
	return true

static func _valid_modes(data: Dictionary) -> bool:
	for key in ["classic", "arcade0", "arcade1", "arcade2"]:
		if not data.has(key):
			continue
		var slot = data[key]
		if not slot is Dictionary or not _valid_kit(slot):
			return false
		if slot.get("act") != 1 or slot.get("cleared") != Enemies.FOES.size() or not slot.get("won") is bool:
			return false
		for field in ["record", "budget", "score", "day"]:
			if not slot.get(field) is int or slot[field] < 0:
				return false
	return true

static func _valid_camps(data: Dictionary) -> bool:
	# Zapis v1 sprzed dwóch warsztatów przechodzi migrację dopiero po odczycie.
	if not data.has("other_camp"):return not data.has("lab")
	var camp = data.other_camp
	if not camp is Dictionary or not _valid_kit(camp,data.act==1):return false
	if not data.get("oasis_done") is bool or (data.act==2 and not data.oasis_done):return false
	if not camp.get("day") is int or camp.day<1 or not camp.get("cash") is int or camp.cash<0:return false
	if not camp.get("owned") is Array or not _number(camp.get("ramp_angle")):return false
	if not _numbers(camp.get("best")) or camp.best.size()!=4:return false
	var levels = data.get("base_levels")
	if not levels is Array or levels.size()!=6:return false
	for n in levels:
		if not n is int or n<0 or n>3:return false
	var lab = data.get("lab")
	if not lab is Dictionary or not lab.get("free") is int or lab.free<0:return false
	if not lab.get("pn") is Dictionary:return false
	for n in lab.pn.values():
		if not n is int or n<0:return false
	for key in ["fitted","plans"]:
		if not lab.get(key) is Array:return false
		for id in lab[key]:
			if not id is String:return false
			if key=="fitted" and id not in lab.plans:return false
	return true

static func valid(data) -> bool:
	if not data is Dictionary or data.get("version") != 1:
		return false
	for key in ["act", "day", "cash", "xp", "cleared", "bp"]:
		if not data.get(key) is int or data[key] < 0:
			return false
	if data.act not in [1,2] or data.cleared > Enemies.FOES.size():
		return false
	if data.has("pilot") and not preload("res://progression/PilotMemory.gd").valid(data.pilot):return false
	if data.has("closet") and not InventorySchema.valid(data.closet):
		return false
	if not _valid_kit(data,data.act==2) or not _valid_modes(data) or not _valid_camps(data):
		return false
	if not _numbers(data.get("best")) or data.best.size() != 4:
		return false
	for key in ["owned", "badges", "bonus"]:
		if not data.get(key) is Array:
			return false
	var damage = data.get("damage", 0)
	if not damage is int or damage < 0:
		return false
	if damage > 0 and (data.cleared >= Enemies.FOES.size() or damage >= Enemies.FOES[data.cleared].power):
		return false
	# Postęp na trasie Aktu II pojawił się w v40.
	var south = data.get("south", 0)
	var wound = data.get("south_damage", 0)
	if not south is int or not wound is int or south < 0 or south > Enemies.POLAR.size() or wound < 0:
		return false
	if wound > 0 and (south >= Enemies.POLAR.size() or wound >= Enemies.POLAR[south].power):
		return false
	# Wcześniejsze wersje v1 nie miały dziennika ani części statystyk.
	# Sprawdzamy dane używane przed migracją, bez wymagania nowych pól.
	for key in ["record", "polar", "old_polar", "ramp_angle", "voyages", "hearts", "chests", "opened", "skin", "contract", "boss_id"]:
		if data.has(key) and not _number(data[key]):
			return false
	for key in ["bonus", "stats", "skins", "jobs", "relics", "kills", "perks", "trials"]:
		if data.has(key) and not _numbers(data[key]):
			return false
	for key in ["ench", "calendar", "journey"]:
		if data.has(key) and not data[key] is Dictionary:
			return false
	for value in data.get("ench", {}).values():
		if not _number(value):
			return false
	var calendar = data.get("calendar", {})
	if not _number(calendar.get("day", -1)):
		return false
	if calendar.has("progress") and (not _numbers(calendar.progress) or calendar.progress.size() < 3):
		return false
	return true

func inspect(index: int) -> Dictionary:
	var path = directory.path_join(NAMES[index])
	var found = false
	for file in [path, path + ".bak"]:
		if not FileAccess.file_exists(file):
			continue
		found = true
		var stream = FileAccess.open(file, FileAccess.READ)
		if not stream:
			continue
		var length = stream.get_length()
		if length <= 4 or length >= MAX_BYTES or stream.get_32() > length - 4:
			stream.close()
			continue
		stream.seek(0)
		var data = stream.get_var(false)
		stream.close()
		if valid(data):
			return {"data":data, "backup":file != path}
	return {"damaged":true} if found else {}

# Najpierw pełny plik tymczasowy. Po odczycie z kopii nie nadpisuj jej
# uszkodzonym plikiem głównym. Pusty komunikat oznacza sukces.
func write(index: int, state: Dictionary, from_backup: bool) -> String:
	var name = NAMES[index]
	var temporary = directory.path_join(name + ".tmp")
	var stream = FileAccess.open(temporary, FileAccess.WRITE)
	if not stream:
		return "Zapis nie powiódł się. Sprawdź miejsce na dysku."
	stream.store_var(state, false)
	stream.flush()
	var error = stream.get_error()
	var length = stream.get_length()
	stream.close()
	# Nie obracaj dobrej kopii, jeśli czytnik odrzuciłby plik tymczasowy.
	if error != OK or length <= 4 or length >= MAX_BYTES:
		DirAccess.remove_absolute(temporary)
		if length >= MAX_BYTES:
			return "Zapis przekracza limit rozmiaru. Zachowano poprzedni stan."
		return "Nie udało się ukończyć zapisu."
	var folder = DirAccess.open(directory)
	if not folder:
		return "Nie można otworzyć folderu zapisu."
	if folder.file_exists(name):
		var suffix = ".invalid" if from_backup else ".bak"
		if folder.rename(name, name + suffix) != OK:
			return "Nie udało się zabezpieczyć uszkodzonego zapisu." if from_backup else "Nie można wykonać kopii zapisu."
	if folder.rename(name + ".tmp", name) != OK:
		return "Błąd zapisu. Poprzedni stan pozostał w kopii."
	return ""
