extends SceneTree

# Sprawdzamy obsługę rzeczywistych zdarzeń spacji, od dźwięku po zużycie
# paliwa. Profil działa tylko w pamięci, bez zapisu na dysk.
class Pilot extends "res://Main.gd":
	func _ready():
		saving=false
		s=initial()
		meta.setup(self)
		progress.setup(s)
		s.motion=false
		s.audio=true
		set_physics_process(false)
var errors=0
var u
func check(ok,detail):
	if not ok:
		push_error(detail)
		errors+=1
func key(pressed):
	var e=InputEventKey.new()
	e.keycode=KEY_SPACE
	e.pressed=pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()
func tick(n):
	for i in n:u._physics_process(1./60)
func _initialize():
	run.call_deferred()
func run():
	u=Pilot.new()
	root.add_child(u)
	await process_frame
	for i in [3,6,9,12,15,2]:
		u.s.gear=[1,2,i,0]
		u.go("flight")
		await process_frame
		tick(40)
		key(true)
		tick(2)
		key(false)
		tick(ceili(u.Data.RAMP_TIME*60)-42+8)
		check(u.sim.f.ramp==1.0,"Brak startu na końcu rampy")
		check(u.sim.f.fuel==1.0 and not u.sim.f.boost,"Zużycie po naciśnięciu na rampie")
		key(true)
		tick(13)
		var fuel=u.sim.f.fuel
		check(fuel<1.0 and u.motor_noise.volume_db> -25.0,"Brak ciągu "+str(i))
		key(false)
		tick(1)
		if u.sim.f.mode==1:check(not u.sim.f.boost and u.sim.f.fuel==fuel,"Ciąg pozostał po zwolnieniu")
		tick(20)
		if i==6:
			check(u.sim.f.fuel<fuel and u.sim.f.boost,"Fajerwerki zgasły")
		else:
			check(u.sim.f.fuel==fuel and u.motor_noise.volume_db< -60.0,"Ucieczka paliwa lub dźwięk")
		u._pause()
		check(u.air_noise.stream_paused and u.motor_noise.stream_paused,"Dźwięk w pauzie")
		u._pause()

		u.go("work")
		await process_frame
	# Pozwól odtworzyć do końca krótkie efekty dźwiękowe.
	await create_timer(.62).timeout
	u.queue_free()
	await process_frame
	await create_timer(.4).timeout
	if errors==0:print("PASS  •  spacja na rampie i w locie, odcięcie ciągu, fajerwerki, dźwięk i pauza")
	quit(1 if errors else 0)
