extends SceneTree

# Ciągłość ruchu przy starcie, po puszczeniu steru oraz po naciśnięciu S.
const Sim = preload("res://Sim.gd")
const Data = preload("res://Data.gd")
const DT = 1.0/60.0
var failures = 0
var max_nose = 0.0
var max_release = 0.0

func check(ok,reason):
	if not ok:
		failures += 1
		push_error(reason)

func launch(wing,engine=0):
	var run = Sim.new({"act":1,"gear":[0,wing,engine,0],"levels":[0,0,0],"record":0,"cleared":0,"assist":false})
	while run.f.ramp < 1:
		var old = run.f.angle
		run.step(DT)
		if run.f.ramp > 0.8:
			max_nose = maxf(max_nose,absf(rad_to_deg(angle_difference(old,run.f.angle))))
	return run

func steering(wing,direction):
	var run = launch(wing)
	while absf(run.f.trim)<deg_to_rad(165.0) and run.time_air<2.0:
		var old = run.f.angle
		run.step(DT,direction)
		max_nose = maxf(max_nose,absf(rad_to_deg(angle_difference(old,run.f.angle))))
	check(absf(run.f.trim)>=deg_to_rad(165.0), "Obrót przed puszczeniem steru")
	var heading = Vector2(run.f.vx,run.air_y).angle()
	var trim = run.f.trim
	run.step(DT)
	max_release = maxf(max_release,absf(rad_to_deg(angle_difference(heading,Vector2(run.f.vx,run.air_y).angle()))))
	check(is_equal_approx(trim,run.f.trim),"Po puszczeniu klawisza zmienił się kąt dzioba")
	for frame in 50:
		var old = run.f.angle
		run.step(DT,0,false,false,false,frame==0)
		max_nose = maxf(max_nose,absf(rad_to_deg(angle_difference(old,run.f.angle))))
	check(is_zero_approx(run.f.trim) and run.f.spins==0,"Jedno naciśnięcie S ma wyrównać, bez zaliczenia obrotu")

func throttle(index):
	var run = launch(2,index)
	var engine = run.engine
	run.step(DT)
	check(not run.f.boost,"Samoczynne odpalenie silnika "+engine.id)
	run.step(DT,0,true,true)
	var fuel = run.f.fuel
	for frame in 18:run.step(DT)
	if engine.id=="powder":
		check(run.f.boost and run.f.fuel<fuel,"Fajerwerki powinny palić się po zwolnieniu spacji")
	else:
		check(not run.f.boost and run.f.fuel==fuel,"Zużycie paliwa po puszczeniu spacji "+engine.id)
		if engine.mode==1:
			run.step(DT,0,true,true)
			check(run.f.boost and run.f.fuel<fuel,"Wznowienie ciągu "+engine.id)
		elif engine.mode==3:
			check(run.f.charges==run.f.max_charges-1,"Jeden impuls na naciśnięcie "+engine.id)

func _initialize():
	for wing in Data.KIT[1].size():
		for direction in [-1,1]:
			steering(wing,direction)
	for engine in Data.KIT[2].size():
		throttle(engine)
	check(max_nose<=5.01,"Przeskok dzioba na starcie lub przy wyrównaniu")
	check(max_release<=1.5,"Skok kierunku lotu po puszczeniu steru")
	print("Maksymalna zmiana w jednej klatce przy 60 Hz • dziób %.2f° • kierunek po puszczeniu %.2f° • błędy %d" % [max_nose,max_release,failures])
	quit(1 if failures else 0)
