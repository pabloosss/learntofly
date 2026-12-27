extends SceneTree

## Mierzy budowę poleceń CanvasItem na CPU. Nie mierzy GPU ani VSync.
class Probe extends "res://view/FlightView.gd":
	var durations := PackedInt64Array()
	func _draw():
		var start = Time.get_ticks_usec()
		super._draw()
		durations.append(Time.get_ticks_usec() - start)

const Sim = preload("res://flight/FlightSession.gd")
const SAMPLES = 180

func _initialize():
	measure.call_deferred()

func measure():
	var v = Probe.new()
	var state = {"act":1, "gear":[1,2,1,0], "levels":[1,2,0], "record":386, "cleared":0}
	v.size = Vector2(1280,800)
	v.position = Vector2(96,0)
	v.scale = Vector2(1.35,1.35)
	root.add_child(v)
	for scenario in [["rampa",0,0], ["farma",34,0], ["młyn",700,1], ["morze",2928,4], ["pustynia",5780,6]]:
		state.cleared = scenario[2]
		v.f = Sim.new(state).f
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
		print("CPU ", scenario[0], " ", v.durations[SAMPLES/2], " ", v.durations[int(SAMPLES*.95)], " µs")
	v.free()
	collision_cost()
	quit()


# Jeden przebieg rozgrzewkowy i dziewięć mierzonych. 200 pozycji na cel.
func collision_cost():
	var collision = preload("res://physics/BossCollision.gd")
	var enemies = preload("res://enemies/Enemies.gd")
	var state = {"scale_dist":1.0, "x":0.0, "y":1.0, "angle":0.0, "t":15.0}
	var dt := 1.0 / 144
	var targets = enemies.FOES + enemies.BOSSES
	for foe in targets:
		collision.surface(foe, 12.0, 0.0, 1.0, 10.0)
	var timings = []
	for attempt in 10:
		var start = Time.get_ticks_usec()
		var hits = 0
		for foe in targets:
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
		if attempt:
			timings.append(Time.get_ticks_usec() - start)
		if hits != 1193:
			push_error("Inna liczba trafień niż w v20 (oczekiwano 1193 z 2000)")
	timings.sort()
	print("CPU kolizje • mediana z 9 serii po 2000 sprawdzeń • ", timings[4], " µs")
