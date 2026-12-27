extends RefCounted

const Catalog = preload("res://progression/Catalog.gd")

## Kampania zachowuje zakupione części, tryby budżetowe zwracają ich pełny koszt.
enum Purchase { BOUGHT, EQUIPPED, MAX_LEVEL, LOCKED, INSUFFICIENT }

static func max_level(index: int) -> int:
	return Catalog.COSTS[index].size()

static func next_price(state: Dictionary, index: int) -> int:
	var level = state.levels[index]
	return 0 if level >= max_level(index) else Catalog.COSTS[index][level]

static func locked(item: Dictionary, omega: bool) -> bool:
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
	var item = Catalog.KIT[slot][index]
	if locked(item, omega):
		return Purchase.LOCKED
	var owned = item.id in state.owned
	if not owned:
		if state.cash < item.price:
			return Purchase.INSUFFICIENT
		state.cash -= item.price
		state.owned.append(item.id)
	state.gear[slot] = index
	return Purchase.EQUIPPED if owned else Purchase.BOUGHT

# Pierwsze rzędy konstruktora to części. Następne to poziomy rampy i baku.
static func row_limit(row: int, omega: bool) -> int:
	if row >= Catalog.KIT.size():
		return max_level(row - Catalog.KIT.size())
	var parts = Catalog.KIT[row]
	var last = parts.size() - 1
	while last > 0 and locked(parts[last], omega):
		last -= 1
	return last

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
