extends SceneTree

## Ekran szybszy niż fizyka. Kamera i partner muszą zobaczyć ten sam moment.
const World = preload("res://world/World.gd")
const View = preload("res://view/FlightView.gd")
const Sim = preload("res://flight/FlightSession.gd")
const PHYSICS_HZ = 144
const RATE = 1000.0
const SPEED = 21.0
var checks := 0
var errors := 0

func check(passed: bool, why: String):
	checks += 1
	if not passed:
		if errors < 8: push_error(why)
		errors += 1


func record(v, state, tick: int):
	var t = float(tick)/PHYSICS_HZ
	var m = World.OASIS - SPEED * 0.5 + SPEED*t
	state.t = 9.0 + t
	state.x = World.map_m(m, RATE)
	state.y = 10.0 + t * 8.0
	state.companions = [{
		"m":m+1.0, "x":World.map_m(m+1.0,RATE), "y":state.y+2.0,
		"angle":wrapf(PI - .5 + t, -PI, PI), "name":"Partner"
	}]
	v.record_step(state)


func replay(fps: int):
	var v = View.new()
	var state = Sim.new({"act":2, "gear":[0,0,0,0], "levels":[0,0,0], "record":0,
		"cleared":7, "voyages":0, "polar":0}).f
	state.ramp = 1.0
	state.vx = SPEED
	state.scale_dist = RATE
	v.equip = state.ids
	record(v,state,0)
	var tick = 0
	for i in fps:
		var steps = float(i) * PHYSICS_HZ / fps
		var part = steps - floorf(steps)
		while tick <= floori(steps):
			tick += 1
			record(v,state,tick)
		check(v.frames.advance(part), "Pominięta klatka przy %d FPS" % fps)
		v.f = v.frames.sample_at(part)
		check(not v.frames.advance(part), "Ponowne rysowanie próbki")
		v.camera.frame(v,1.0/fps,i==0)
		var t = float(i) / fps
		var guest = v.f.companions[0]
		var m = World.OASIS + (t-.5) * SPEED
		check(absf(World.track_m(v.f.x,RATE)-m)<.00001,"Nieciągły ruch lokalnej postaci")
		check(absf(v.screen_x(guest.x)-v.origin-World.TRACK_PIXELS)<.00001,"Ruch partnera w oazie")
		check(absf(guest.y-v.f.y-2.0)<.00001,"Ruch pionowy partnera")
		check(absf(angle_difference(guest.angle,PI-.5+t))<.00001,"Skok partnera przy ±180°")
		check(absf(v.frames.latest.companions[0].y-state.y-2.0)<.00001,"Interpolacja zmieniła stan fizyki")
		check(absf(v.actor.y-(v.ground-World.pilot_height(v.f.y)))<.001,"Pionowy środek hitboxu")
	v.freeze_motion()
	check(not v.frames.advance(1.0) and v.f.x==state.x, "Dryf po zatrzymaniu")
	v.free()


func trail_at_water():
	var v = View.new()
	v.f = Sim.new({"act":1, "gear":[0,0,0,0], "levels":[0,0,0], "record":0, "cleared":0}).f
	v.f.ramp = 1.0
	v.f.t = 9.0
	v.equip = v.f.ids
	for y in [2.0, 1.5, 0.4, 0.0, 0.4, 1.8]:
		v.f.y = y
		v.f.x += 0.3
		v.clock += 1.0 / PHYSICS_HZ
		v.camera.frame(v, 1.0 / PHYSICS_HZ, false)
		v.sky._trail(v, 0.0, 0.2)
		var point = v.sky.trail[-1]
		check(absf(v.ground - point.y - v.actor.y) < 0.001, "Smuga oddzieliła się od pilota nad wodą")
		check(absf(v.screen_x(point.x) - v.actor.x) < 0.001, "Boczny dryf smugi")
	v.free()


func _initialize():
	trail_at_water()
	for fps in [30,60,120,144,240]:
		replay(fps)
	print("Kadr i partner LAN • %d kontroli, błędy %d • 30–240 FPS" % [checks,errors])
	quit(1 if errors else 0)
