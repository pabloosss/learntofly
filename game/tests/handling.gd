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

func ramp():
	var frames = roundi(Data.RAMP_TIME/DT)
	check(frames==129 and is_equal_approx(Data.RAMP_TIME,2.15),"Czas zjazdu po rampie")
	for rank in range(11):
		var run = Sim.new({"act":1,"gear":[0,0,0,0],"levels":[rank,rank,0],"record":0,"cleared":0})
		var f = run.f
		check(f.run_level==rank and f.start_h==9.0+5.5*rank,"Wysokość lub długość rampy")
		check(f.ramp_duration==Data.RAMP_TIME and is_equal_approx(f.run_speed*3.6,56.0+7.0*rank),"Prędkość zależna od poziomu rampy")
		for i in frames:
			var speed = f.vx
			run.step(DT)
			check(f.vx>speed and f.x==0.0 and run.time_air==0.0,"Przyspieszenie przed wybiciem")
			check((f.ramp==1.0)==(i==frames-1),"Wybicie za wcześnie lub za późno")
		check(f.y==f.start_h and is_equal_approx(f.vx,f.run_speed) and is_equal_approx(f.vy/f.vx,f.takeoff_slope),"Wysokość i kąt wybicia")
		run.step(DT)
		check(f.x>0.0 and run.time_air>0.0,"Brak przejścia z rampy do lotu")
	# Hulajnoga zyskuje dokładnie 14 km/h. Sprawdź obie strony granicy
	# zielonego pola i kilka naciśnięć w tym samym przejeździe.
	var green = ceili(0.68*frames)
	for presses in [[],[green-1],[green],[frames],[green,green+1,frames]]:
		var run = Sim.new({"act":1,"gear":[2,0,0,0],"levels":[0,0,0],"record":0,"cleared":0})
		for tick in range(1,frames+1):
			run.step(DT,0,false,false,tick in presses)
		var success = green in presses or frames in presses
		var gain = (run.f.vx-run.f.run_speed)*3.6
		check(run.kicked==success and is_equal_approx(gain,14.0 if success else 0.0),"Błędna premia za wybicie klawiszem E")
	print("Rampa • 11 poziomów • 9–64 m • 129 klatek przy 60 Hz • wybicie E")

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

func manual_pitch():
	# To samo przytrzymanie po starcie ma zmienić faktyczny kierunek
	# w ciągu 0,4 s, jeszcze przed puszczeniem klawisza.
	for direction in [-1,1]:
		var run = launch(0)
		for tick in 24:run.step(DT,direction)
		var heading = rad_to_deg(Vector2(run.f.vx,run.air_y).angle())
		check(direction*heading>10.0 and direction*run.f.vy>1.0, "Brak odpowiedzi na ster przed puszczeniem")
		print("Ster %d • po 0,4 s kąt szybowania %.1f° • ruch pionowy %.1f m/s" % [direction,heading,run.f.vy])

func energy(hz):
	# Trzy takie same starty. Po sekundzie celowania wyrównaj klawiszem S.
	var dt = 1.0/hz
	var speed = []
	var height = []
	for angle in [-25,0,25]:
		var run = Sim.new({"act":1,"gear":[0,2,0,0],"levels":[0,6,0],"record":0,"cleared":0,"assist":false})
		while run.f.ramp < 1:run.step(dt)
		run.mouse_pitch = deg_to_rad(angle)
		for tick in hz:
			run.step(dt)
			if tick+1==roundi(0.25*hz) and angle==-25:
				check(run.f.vy<0.0,"Nurkowanie myszą nie zaczęło się w ciągu ćwierć sekundy")
		height.append(run.f.y)
		run.mouse_pitch = null
		for tick in roundi(hz*0.7):run.step(dt,0,false,false,false,tick==0)
		check(is_zero_approx(run.f.trim) and absf(run.f.vy)<1.0,"Powrót do poziomu po manewrze")
		speed.append(run.f.vx)
	check(height[0]<height[1]-4 and height[2]>height[1]+3,"Zmiana pułapu przy sterowaniu myszą")
	check(speed[0]>speed[1]+4 and speed[2]<speed[1]-2,"Zachowanie rozpędu z nurkowania i utrata prędkości we wznoszeniu")
	return speed

func _initialize():
	ramp()
	manual_pitch()
	var base = energy(60)
	for hz in [30,120]:
		var speeds = energy(hz)
		for i in 3:check(absf(base[i]-speeds[i])<0.25,"Ster zależny od częstotliwości fizyki")
	for wing in Data.KIT[1].size():
		for direction in [-1,1]:
			steering(wing,direction)
	for engine in Data.KIT[2].size():
		throttle(engine)
	check(max_nose<=5.01,"Przeskok dzioba na starcie lub przy wyrównaniu")
	check(max_release<=1.5,"Skok kierunku lotu po puszczeniu steru")
	print("Maksymalna zmiana w jednej klatce przy 60 Hz • dziób %.2f° • kierunek po puszczeniu %.2f° • błędy %d" % [max_nose,max_release,failures])
	quit(1 if failures else 0)
