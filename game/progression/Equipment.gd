extends RefCounted

const Catalog = preload("res://progression/Catalog.gd")

## Kampania zachowuje zakupione części, tryby budżetowe zwracają ich pełny koszt.
const Polar = preload("res://progression/PolarGear.gd")
enum Purchase { BOUGHT, EQUIPPED, MAX_LEVEL, LOCKED, INSUFFICIENT, NEED_RESEARCH }

static func max_level(index: int) -> int:
	return Catalog.COSTS[index].size()

static func next_price(state: Dictionary, index: int) -> int:
	var level = state.levels[index]
	if level >= max_level(index):return 0
	var cost: int = Catalog.COSTS[index][level]
	return roundi(cost * 1.4) if state.get("act",1)==2 else cost

static func locked(item: Dictionary, omega: bool, act: int=1) -> bool:
	# W przystani nawet Omega wymaga wyłącznie badań i zakupu.
	if act==2:return false
	return not omega and item.id.begins_with("omega_")

static func upgrade(state: Dictionary, index: int) -> Purchase:
	if state.levels[index] >= max_level(index):
		return Purchase.MAX_LEVEL
	var price = next_price(state, index)
	if price > state.cash:
		return Purchase.INSUFFICIENT
	state.cash -= price
	state.levels[index] += 1
	return Purchase.BOUGHT

static func equip(state: Dictionary, slot: int, index: int, omega: bool) -> Purchase:
	var items = Polar.KIT if state.get("act",1)==2 else Catalog.KIT
	var item = items[slot][index]
	if not Polar.available(state,item):return Purchase.NEED_RESEARCH
	if locked(item, omega, state.get("act",1)):
		return Purchase.LOCKED
	var owned = item.id in state.owned
	if not owned:
		if state.cash < item.price:
			return Purchase.INSUFFICIENT
		state.cash -= item.price
		state.owned.append(item.id)
	state.gear[slot] = index
	return Purchase.EQUIPPED if owned else Purchase.BOUGHT

# Indeks w zapisie i atlasie jest stały. Nowe pojazdy trafiają pomiędzy
# starsze modele wyłącznie w książce i na liście zakupów za budżet.
const GROUPS=["Lot","Napęd","Balast","Jednorazowe"]

static func category(part:Dictionary)->int:
	if part.flat>0:return 3
	if part.mass>1.:return 2
	if part.id in ["can","nitro","dewar"]:return 1
	return 0

static func part_order(slot: int, items:Array=[]) -> Array:
	var parts: Array = Catalog.KIT[slot] if items.is_empty() else items
	var order = range(parts.size())
	if slot == 0:
		order.sort_custom(func(a, b): return parts[a].price < parts[b].price)
	if slot==3:
		order.sort_custom(func(a,b):
			var ga=category(parts[a])
			var gb=category(parts[b])
			return ga<gb if ga!=gb else parts[a].price<parts[b].price
		)
	return order

# Plus i minus w konstruktorze przechodzą po cenach. Zwracamy indeks zapisu.
static func step_index(row: int, current: int, change: int, omega: bool) -> int:
	if row >= Catalog.KIT.size():
		return clampi(current + change, 0, max_level(row - Catalog.KIT.size()))
	var order = part_order(row)
	if not omega:
		order = order.filter(func(i): return not locked(Catalog.KIT[row][i], omega))
	var pos = order.find(current)
	if pos < 0:
		return order.back() if change < 0 else current
	return order[clampi(pos + change, 0, order.size() - 1)]

static func cost_at_level(index: int, level: int) -> int:
	var total = 0
	for step in level:
		total += Catalog.COSTS[index][step]
	return total

static func total_cost(state: Dictionary) -> int:
	var total = 0
	for i in Catalog.KIT.size():
		total += Catalog.KIT[i][state.gear[i]].price
	for i in Catalog.COSTS.size():
		total += cost_at_level(i, state.levels[i])
	return total
