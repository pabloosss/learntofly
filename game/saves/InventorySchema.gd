extends RefCounted

## Pola opcjonalne dodawano od v30. Sam odczyt podglądu nie migruje profilu.
const Loot = preload("res://progression/Loot.gd")
const Daily = preload("res://progression/DailyDrops.gd")

static func _valid_opening(entry) -> bool:
	if not entry is Dictionary or entry.get("source") not in Loot.items(2):
		return false
	if not entry.get("prizes") is Array or entry.prizes.size() not in [1, 2]:
		return false
	if not entry.get("new_items") is Array or not entry.get("bound") is bool:
		return false
	var relic = entry.prizes[0]
	if relic not in Loot.items(0):
		return false
	if entry.prizes.size() == 2 and entry.prizes[1] not in Loot.items(1):
		return false
	var collections = Loot.sets_for(entry.source)
	for id in entry.prizes:
		if Loot.info(id).set_id not in collections:
			return false
	for id in entry.new_items:
		if id not in entry.prizes:
			return false
	return not entry.has("rank") or entry.rank == Loot.info(relic).rank

static func _valid_records(records) -> bool:
	if not records is Dictionary:
		return false
	for row in records.values():
		if not row is Dictionary or not row.get("gear") is Array:
			return false
		var distance = row.get("distance")
		if not (distance is int or (distance is float and is_finite(distance))):
			return false
		for part in row.gear:
			if not part is String:
				return false
	return true

static func valid(bag) -> bool:
	if not bag is Dictionary or not bag.get("stock") is Dictionary or not bag.get("wear") is String:
		return false
	for id in bag.stock:
		if not id is String or not bag.stock[id] is int or bag.stock[id] < 1:
			return false
	for key in ["active", "fresh", "order", "awards"]:
		if not bag.get(key) is Array:
			return false
		for id in bag[key]:
			if not id is String:
				return false
	if bag.has("bound"):
		if not bag.bound is Dictionary:
			return false
		for id in bag.bound:
			var n = bag.bound[id]
			if not n is int or n < 1 or n > bag.stock.get(id, 0):
				return false
	if bag.has("history"):
		if not bag.history is Array or bag.history.size() > Loot.RECENT:
			return false
		for entry in bag.history:
			if not _valid_opening(entry):
				return false
	if bag.has("drops") and not Daily.valid_progress(bag.drops):
		return false
	return _valid_records(bag.get("records"))
