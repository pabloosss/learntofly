extends SceneTree

const Catalog = preload("res://progression/Catalog.gd")
const Enemies = preload("res://enemies/Enemies.gd")

## Test przejścia Aktu I na czystym zapisie. Wykorzystuje te same ceny,
## fizykę, progi i nagrody co gra. Lista określa kolejność, dzień zależy od salda.
const SIM = preload("res://flight/FlightSession.gd")
const PROGRESS = preload("res://progression/Progression.gd")
const STEP = 1.0 / 60.0
const UPGRADES = ["długość", "wysokość", "paliwo"]
const PLAN = [
	"długość", "cola", "bag", "wysokość", "box", "wysokość", "kite",
	"potato", "spark", "paliwo", "bat", "paliwo",
	"wysokość", "długość", "duck",
	"paliwo", "paliwo", "brick", "wysokość", "długość", "cart", "powder",
	"sail", "paliwo", "paliwo", "anvil",
	"honey", "ray",
	"paliwo", "paliwo", "meteor"
]

# Próba główna bez sterowania. Kolejne dwie symulują krótką korektę
# kierunku po ćwierć sekundy w powietrzu, bez zmieniania planu zakupów.
const INPUT_START = 15
const INPUT_FRAMES = 12
const LEVEL_FRAME = 42

func _initialize() -> void:
	for direction in [0, 1, -1]:
		var days = _campaign(direction, direction == 0)
		if days == 0:
			quit(1)
			return
		var label = "Sama spacja"
		if direction != 0:
			label = "Spacja, %s przez %.2f s, S po %.2f s" % ["A" if direction > 0 else "D", INPUT_FRAMES * STEP, LEVEL_FRAME * STEP]
		print("%s  •  pełna trasa w %d dni" % [label.replace(".", ","), days])
		if days < 25 or days > 42:
			push_warning("Wynik poza planowanym zakresem 25–42 dni. Sprawdź najdłuższe przestoje.")
	print("PASS  •  Akt I, gotówka i siła uderzeń")
	quit(0)

func _offer(state: Dictionary, id: String) -> Dictionary:
	var upgrade = UPGRADES.find(id)
	if upgrade >= 0:
		var level: int = state.levels[upgrade]
		if level < Catalog.COSTS[upgrade].size():
			return {"upgrade":upgrade, "name":"%s %d" % [id,level + 1], "price":Catalog.COSTS[upgrade][level]}
	else:
		for slot in range(Catalog.KIT.size()):
			for index in range(Catalog.KIT[slot].size()):
				var item: Dictionary = Catalog.KIT[slot][index]
				if item.id == id:
					return {"slot":slot, "index":index, "name":item.name, "price":item.price}
	return {}

func _fail(reason: String) -> int:
	push_error(reason)
	return 0

func _campaign(direction: int, verbose: bool) -> int:
	var state = {"act":1, "gear":[0,0,0,0], "levels":[0,0,0], "cash":0, "record":0, "cleared":0, "assist":true,
		"day":1,"best":[0,0,0,0],"badges":[],"bonus":[],"bp":0,"polar":0,"damage":0,"finished":false}
	var logbook = PROGRESS.new()
	logbook.setup(state)
	var earned = 0
	var spent = 0
	var next = 0
	var passed = PackedStringArray()
	var gap = 0
	var longest_gap = 0
	var first_hit = 0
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
			var correct = flying and air_frames >= INPUT_START and air_frames < INPUT_START + INPUT_FRAMES
			var steer = float(direction) if correct else 0.0
			var level = direction != 0 and flying and air_frames == LEVEL_FRAME
			var before: int = sim.f.next
			sim.step(STEP, steer, flying, flying and air_frames == 0, false, level)
			if day == 1 and flying and direction != 0:
				if air_frames == LEVEL_FRAME - 1 and sim.f.trim * direction <= 0.0:
					return _fail("Nie utrzymano ustawienia po puszczeniu steru.")
				if air_frames == LEVEL_FRAME + 12 and not is_zero_approx(sim.f.trim):
					return _fail("Nie udało się wyrównać klawiszem S.")
			if flying:
				air_frames += 1
			if sim.f.next > before:
				var target: Dictionary = sim.f.foes[before]
				if sim.last_force < target.power or before != state.cleared + hits:
					return _fail("Błędnie zaliczony cel %s." % target.name)
				if first_hit == 0:
					first_hit = day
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
		if r.hits>0:state.damage=0
		state.damage+=r.damage
		state.cleared+=r.hits
		logbook.award(state,r)
		state.day+=1
		state.bp+=r.bp
		state.cash += r.cash
		earned += r.cash
		state.record = maxi(state.record, r.distance)
		if verbose:
			var purchases = ", ".join(orders) if not orders.is_empty() else "oszczędzanie"
			var impact = ", ".join(report) if not report.is_empty() else r.message
			print("D%02d  %s  •  %d m  •  +%d $  •  saldo %d $  %s" % [day, purchases, r.distance, r.cash, state.cash, impact])
		if r.won:
			if state.cleared != Enemies.FOES.size() or r.distance < sim.f.goal or earned - spent != state.cash:
				return _fail("Niepełna trasa lub niespójny bilans.")
			if verbose:
				print("  ·  ".join(passed))
				print("Zdobyto %d $, wydano %d $, zostało %d $. Najdłuższa przerwa między zakupami trwała %d dni." % [earned, spent, state.cash, longest_gap])
			if first_hit < 5 or first_hit > 7:
				push_warning("Pierwszy pokonany cel w dniu %d. Planowany przedział to dni 5–7." % first_hit)
			return day
	return _fail("Nie udało się dotrzeć do oazy w 100 próbach. Zaliczone cele %d." % state.cleared)
