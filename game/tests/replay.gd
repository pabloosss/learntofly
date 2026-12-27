extends SceneTree

## Prawdziwy zegar Godota, wejście w tych samych krokach symulacji.
## scripts/test.py porównuje także stan z klatek, które nie zostały narysowane.
const TICKS = 1440
var pilot
var ticks := 0
var frames := 0
var samples := PackedFloat64Array()
var input_events := {
	313: [KEY_SPACE, true], 340: [KEY_A, true], 357: [KEY_A, false],
	454: [KEY_S, true], 457: [KEY_S, false], 980: [KEY_SPACE, false]
}

class Pilot extends "res://Main.gd":
	func _ready():
		saving = false
		s = initial()
		meta.setup(self)
		progress.setup(s)
		s.motion = false
		s.audio = false
		if "--polar" in OS.get_cmdline_user_args():
			s.oasis_done = true
			Acts.travel(s,2)
			s.boss_id = 0
			s.base_levels[0] = 1
			var key = Polar.module_key(Polar.KIT[0][11].id,0)
			s.lab.plans.append(key)
			s.lab.fitted.append(key)
		s.gear = [11,17,16,11]
		s.levels = [10,10,10]
		go("flight")

func _initialize():
	add_pilot.call_deferred()

func add_pilot():
	pilot = Pilot.new()
	root.add_child(pilot)

func _physics_process(dt):
	if pilot == null:
		return false
	if Engine.physics_ticks_per_second != 144 or absf(dt - 1.0/144.0) > .0000001 or pilot.page != "flight":
		push_error("Zmiana kroku symulacji lub przedwczesny koniec lotu")
		quit(1)
		return true
	var f = pilot.sim.f
	if ticks == TICKS:
		var ok = f.x > 400 and f.fuel < 1 and f.ramp == 1 and not f.over and f.t > 9.99
		var polar = "--polar" in OS.get_cmdline_user_args()
		ok = ok and pilot.s.act == (2 if polar else 1)
		if polar:
			ok = ok and not pilot.target().is_empty() and pilot.sim.buffs.mounts[pilot.gear(0).id] == 1
		print("REPLAY ", samples.to_byte_array().hex_encode().sha256_text(), " ", f.x, " ", f.y, " ", f.next)
		print("Klatki obrazu ", frames, " • kroki symulacji ", ticks)
		if not ok:
			push_error("Próba nie objęła wymaganego odcinka lotu")
		pilot.free()
		quit(0 if ok else 1)
		return true
	if input_events.has(ticks):
		var event = InputEventKey.new()
		event.keycode = input_events[ticks][0]
		event.pressed = input_events[ticks][1]
		Input.parse_input_event(event)
		Input.flush_buffered_events()
	for key in ["t", "x", "y", "vx", "vy", "angle", "fuel", "power", "next", "impact", "ramp"]:
		samples.append(float(f[key]))
	ticks += 1
	return false

func _process(_delta):
	frames += 1
	return false
