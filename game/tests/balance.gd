extends SceneTree

## Test przejścia Aktu I na czystym zapisie. Wykorzystuje te same ceny,
## fizykę, progi i nagrody co gra. Lista określa kolejność, dzień zależy od salda.
const DATA = preload("res://Data.gd")
const SIM = preload("res://Sim.gd")
const STEP = 1.0 / 60.0
const UPGRADES = ["długość", "wysokość", "paliwo"]
const PLAN = [
	"długość", "cola", "bag",
	"wysokość", "box", "wysokość", "kite", "potato",
	"spark", "paliwo", "bat",
	"paliwo", "wysokość", "długość", "duck", "paliwo",
	"paliwo", "brick", "wysokość", "długość", "cart", "powder", "alba",
	"anvil", "paliwo", "paliwo", "honey",
	"ray", "diesel", "paliwo", "paliwo"
]

func _initialize() -> void:
	for frames in [60, 54, 63]:
		var days = _campaign(frames, frames == 60)
		if days == 0:
			quit(1)
			return
		print("A przez %.2f s  •  pełna trasa w %d dni" % [frames * STEP, days])
		if days < 25 or days > 35:
			push_warning("Wynik poza planowanym zakresem 25–35 dni. Sprawdź najdłuższe przestoje.")
	print("PASS  •  Akt I, gotówka i siła uderzeń")
	quit(0)

func _offer(state: Dictionary, id: String) -> Dictionary:
	var upgrade = UPGRADES.find(id)
	if upgrade >= 0:
		var level: int = state.levels[upgrade]
		if level < DATA.COSTS[upgrade].size():
			return {"upgrade":upgrade, "name":"%s %d" % [id,level + 1], "price":DATA.COSTS[upgrade][level]}
	else:
		for slot in range(DATA.KIT.size()):
			for index in range(DATA.KIT[slot].size()):
				var item: Dictionary = DATA.KIT[slot][index]
				if item.id == id:
					return {"slot":slot, "index":index, "name":item.name, "price":item.price}
	return {}

func _fail(reason: String) -> int:
	push_error(reason)
	return 0

func _campaign(lift_frames: int, verbose: bool) -> int:
	var state = {"act":1, "gear":[0,0,0,0], "levels":[0,0,0], "cash":0, "record":0, "cleared":0, "assist":true}
	var earned = 0
	var spent = 0
	var next = 0
	var passed = PackedStringArray()
	var gap = 0
	var longest_gap = 0
	# Granice czasu wykrywają zawieszenie testu. Gra nie ogranicza liczby dni.
	for day in range(1, 101):
		var orders = PackedStringArray()
		while next < PLAN.size():
			var offer = _offer(state, PLAN[next])
			if offer.is_empty():
				return _fail("Brak oferty dla %s" % PLAN[next])
			if offer.price > state.cash:
				break
			if offer.has("upgrade"):
				state.levels[offer.upgrade] += 1
			else:
				state.gear[offer.slot] = offer.index
			state.cash -= offer.price
			spent += offer.price
			orders.append("%s (%d $)" % [offer.name, offer.price])
			next += 1
		if state.cash < 0:
			return _fail("Zakup przekracza saldo.")
		gap = gap + 1 if orders.is_empty() else 0
		longest_gap = maxi(longest_gap, gap)
		var sim = SIM.new(state)
		var air_frames = 0
		var reward = 0
		var hits = 0
		var report = PackedStringArray()
		for frame in range(60 * 190):
			var flying = sim.f.ramp >= 1.0
			var steer = 1.0 if flying and air_frames < lift_frames else 0.0
			var before: int = sim.f.next
			sim.step(STEP, steer, flying, false, false)
			if flying:
				air_frames += 1
			if sim.f.next > before:
				var target: Dictionary = DATA.FOES[before]
				if sim.last_force < target.power or before != state.cleared + hits:
					return _fail("Błędnie zaliczony cel %s." % target.name)
				hits += 1
				reward += target.cash
				passed.append("%s D%d" % [target.name, day])
				report.append("%s %d/%d" % [target.name, sim.last_force, target.power])
			if sim.f.over:
				break
		if not sim.f.over:
			return _fail("Lot nie zakończył się w czasie testu.")
		var r: Dictionary = sim.results()
		var base = 0
		for amount in r.pays:
			base += amount
		if r.hits != hits or r.cash != base + reward:
			return _fail("Dzień %d. Nie zgadzają się trafienia lub wypłata." % day)
		state.cash += r.cash
		earned += r.cash
		state.cleared += hits
		state.record = maxi(state.record, r.distance)
		if verbose:
			var purchases = ", ".join(orders) if not orders.is_empty() else "oszczędzanie"
			var impact = ", ".join(report) if not report.is_empty() else r.message
			print("D%02d  %s  •  %d m  •  +%d $  •  saldo %d $  %s" % [day, purchases, r.distance, r.cash, state.cash, impact])
		if r.won:
			if state.cleared != DATA.FOES.size() or r.distance < sim.f.goal or earned - spent != state.cash:
				return _fail("Niepełna trasa lub niespójny bilans.")
			if verbose:
				print("  ·  ".join(passed))
				print("Zdobyto %d $, wydano %d $, zostało %d $. Najdłużej bez zakupu  •  %d dni." % [earned, spent, state.cash, longest_gap])
			return day
	return _fail("Nie udało się dotrzeć do oazy w 100 próbach. Zaliczone cele %d." % state.cleared)
