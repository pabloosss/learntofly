extends SceneTree

# Użyj np. --fixed-fps 144. Prawdziwa pętla Godota opróżnia kolejkę
# rysowania również pomiędzy krokiem fizyki a klatką ekranową.
const Sim=preload("res://flight/FlightSession.gd")

class Pilot extends "res://view/FlightView.gd":
	var run
	var ticks=0
	# Ten sam odcinek wznoszenia przy każdej częstotliwości fizyki.
	var first_tick=ceili(215.0*Engine.physics_ticks_per_second/60.0)
	var end_tick=ceili(295.0*Engine.physics_ticks_per_second/60.0)
	var draws=0
	var rewinds=0
	var old_clock=-1.0
	var prev=0.0
	var worst=0.0
	var count=0
	var wrong_pose=false

	func _physics_process(dt):
		run.mouse_pitch=deg_to_rad(25.0)
		ticks+=1
		run.step(dt,0,true)
		record_step(run.f)

	func _bird(n,x,y,w,cx,cy,mod=Color.WHITE):
		if f.ramp>=1 and not f.soft and not f.over and n!=7:
			wrong_pose=true
		super._bird(n,x,y,w,cx,cy,mod)

	func _draw():
		super._draw()
		if ticks>=first_tick and ticks<end_tick:
			draws+=1
			if clock<old_clock-.000001:rewinds+=1
		old_clock=clock

	func _process(dt):
		super._process(dt)
		# Odczyt po rysowaniu, z ostatniej pozycji widocznej w tej klatce.
		observe.call_deferred()

	func observe():
		if ticks>=first_tick and ticks<end_tick:
			if count>0:worst=maxf(worst,absf(prev-actor.y))
			prev=actor.y
			count+=1

func _initialize():
	go.call_deferred()

func go():
	var v=Pilot.new()
	v.run=Sim.new({"act":1,"gear":[8,13,16,6],"levels":[6,2,3],"record":0,"cleared":0,"assist":false})
	v.record_step(v.run.f)
	v.size=Vector2(1280,800)
	root.add_child(v)
	while v.ticks<v.end_tick:await process_frame
	var ok=v.rewinds==0 and v.draws>0 and v.draws<=v.count and v.worst<.5
	print("Wznoszenie • klatki %d • rysowania %d • cofnięcia %d • skok %.4f px"%[v.count,v.draws,v.rewinds,v.worst])
	v.set_physics_process(false)
	var state=v.run.f
	state.stall=true
	for i in 12:
		state.t+=.10
		v.record_step(state)
		await process_frame
	ok=ok and not v.wrong_pose
	v.freeze_motion()
	await process_frame
	var point=v.actor
	await process_frame
	ok=ok and v.actor==point
	state.over=true
	for i in 3:
		var before=state.t+state.crash
		state.crash+=1.0/Engine.physics_ticks_per_second
		v.record_step(state)
		await process_frame
		# Klatka może wypaść między dwoma krokami końcowej animacji.
		ok=ok and v.clock>=before-.000001 and v.clock<=state.t+state.crash+.000001
	v.free()
	if not ok:push_error("Drgania, nieciągłość pozy lub zatrzymana animacja końca lotu")
	quit(0 if ok else 1)
