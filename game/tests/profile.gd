extends SceneTree

## Mierzy budowę poleceń CanvasItem na CPU. Nie mierzy GPU ani VSync.
class Probe extends "res://view/FlightView.gd":
	var durations := PackedInt64Array()
	func _draw():
		var start = Time.get_ticks_usec()
		super._draw()
		durations.append(Time.get_ticks_usec() - start)

# W v35 podpowiedzi czytały przypisania z rodzica. Ten sam układ
# pozwala porównać obie wersje bez uruchamiania menu i usług gry.
class FlightHost extends Control:
	var controls = preload("res://flight/FlightControls.gd").new()

const Enemies = preload("res://enemies/Enemies.gd")
const Sim = preload("res://flight/FlightSession.gd")
const SAMPLES = 180
# Próbki v35 dla każdego z siedmiu celów i trzech morsów. Porównanie
# osobno wykrywa również przesunięcia niewidoczne w sumie trafień.
const EXPECTED_HITS = [97, 89, 123, 115, 123, 110, 120, 107, 120, 118]

func _initialize():
	measure.call_deferred()

func measure():
	var v = Probe.new()
	var state = {"act":1, "gear":[1,2,1,0], "levels":[1,2,0], "record":386, "cleared":0, "polar":0}
	var host = FlightHost.new()
	root.add_child(host)
	v.size = Vector2(1280,800)
	v.position = Vector2(96,0)
	v.scale = Vector2(1.35,1.35)
	host.add_child(v)
	var walrus = Enemies.BOSSES[0]
	# Nazwa, początkowy metr trasy i liczba pokonanych celów z farmy.
	# Dwa ostatnie kadry to przelot nad przystanią i dojście do morsa.
	for scenario in [
		["rampa", 0, 0], ["farma", 34, 0], ["młyn", 700, 1],
		["morze", 2928, 4], ["pustynia", 5780, 6],
		["przystań", 34, 7], ["mors", walrus.x - 22, 7]
	]:
		state.cleared = scenario[2]
		state.act = 2 if state.cleared == Enemies.FOES.size() else 1
		v.f = Sim.new(state, Sim.BASE, walrus if state.act == 2 else {}).f
		var f = v.f
		f.revisit = {}
		f.vx = 21.0
		f.speed = 21.0
		f.y = 8.0
		for i in SAMPLES + 24:
			if i == 24:
				v.durations.clear()
			f.t = (0.25 if scenario[1] == 0 else 8.0) + i/144.0
			f.ramp = minf(1, f.t / f.ramp_duration)
			f.x = 0.0 if f.ramp < 1 else scenario[1] + i*f.vx/144.0
			v.queue_redraw()
			await process_frame
		v.durations.sort()
		if v.durations.size() != SAMPLES:
			push_error("Niepełna seria pomiarów")
			quit(1)
			return
		if state.act == 2 and v.enemy.get("name", "") != walrus.name:
			push_error("Brak aktywnego przeciwnika w Akcie II")
			quit(1)
			return
		print("CPU ", scenario[0], " ", v.durations[SAMPLES/2], " ", v.durations[int(SAMPLES*.95)], " µs")
	host.free()
	quit(0 if collision_cost() else 1)


# Jeden przebieg rozgrzewkowy i dziewięć mierzonych. 200 pozycji na cel.
func collision_cost():
	var collision = preload("res://physics/BossCollision.gd")
	var state = {"scale_dist":1.0, "x":0.0, "y":1.0, "angle":0.0, "t":15.0}
	var dt := 1.0 / 144
	var targets = Enemies.FOES + Enemies.BOSSES
	for foe in targets:
		collision.surface(foe, 12.0, 0.0, 1.0, 10.0)
	var timings = []
	for attempt in 10:
		var start = Time.get_ticks_usec()
		var counts = []
		for foe in targets:
			var hits = 0
			for i in 200:
				var side = -1.0 if i % 2 else 1.0
				state.x = foe.x + (i - 100) * .16
				state.y = (i % 37) / 37.0 * foe.h
				state.angle = i * .115
				state.t = 9.0 + dt * i
				var previous = state.x - side * dt * 100
				var hit = collision.crossing(foe, previous, state.y - .2, state.angle - .004, state, dt)
				if not hit.is_empty():
					hits += 1
			counts.append(hits)
		if attempt:
			timings.append(Time.get_ticks_usec() - start)
		if counts != EXPECTED_HITS:
			push_error("Obrys v35 • otrzymano %s, oczekiwano %s" % [counts, EXPECTED_HITS])
			return false
	timings.sort()
	print("CPU kolizje • mediana z 9 serii po 2000 sprawdzeń • ", timings[4], " µs")
	return true
