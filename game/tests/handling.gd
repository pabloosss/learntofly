extends SceneTree

const World = preload("res://world/World.gd")
const Catalog = preload("res://progression/Catalog.gd")

# Ciągłość ruchu przy starcie, po puszczeniu steru oraz po naciśnięciu S.
const Sim = preload("res://flight/FlightSession.gd")
const DT = 1.0/60.0
var failures = 0
var max_nose = 0.0
var max_release = 0.0

func check(ok,reason):
	if not ok:
		failures += 1
		push_error(reason)

func ramp():
	var frames = roundi(World.RAMP_TIME/DT)
	check(frames==129 and is_equal_approx(World.RAMP_TIME,2.15),"Czas zjazdu po rampie")
	for rank in range(11):
		var run = Sim.new({"act":1,"gear":[0,0,0,0],"levels":[rank,rank,0],"record":0,"cleared":0})
		var f = run.f
		check(f.run_level==rank and f.start_h==9.0+5.5*rank,"Wysokość lub długość rampy")
		check(f.ramp_duration==World.RAMP_TIME and is_equal_approx(f.run_speed*3.6,56.0+7.0*rank),"Prędkość zależna od poziomu rampy")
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

func launch(wing,engine=0,altitude_rank=0):
	var run = Sim.new({"act":1,"gear":[0,wing,engine,0],"levels":[0,altitude_rank,0],"record":0,"cleared":0,"assist":false})
	while run.f.ramp < 1:
		var old = run.f.angle
		run.step(DT)
		if run.f.ramp > 0.8:
			max_nose = maxf(max_nose,absf(rad_to_deg(angle_difference(old,run.f.angle))))
	return run

# Zmiana kierunku wektora (vx, vy) po puszczeniu steru przy 60 Hz
# w bazie v41. Osobne wyniki dla obrotów w lewo i w prawo.
const ROTOR_RELEASE = {
	"mill": [-0.595, -1.971], "rotor": [-0.674, -2.298],
	"gyro": [-0.804, -2.471], "mixer": [-0.913, -2.464],
	"dragon": [-0.863, -4.802], "heli": [-0.642, -0.770]
}

func glide_heading(run):
	# Skrzydło skręca wektor nośny, wirnik obraca wyłącznie ciąg.
	# Przy zawisie śmigłowca air_y pomija opadanie i daje pozorny skok kąta.
	return Vector2(run.f.vx, run.f.vy if run.rotor else run.air_y).angle()

func steering(wing,direction):
	# Z wysokiej rampy także przy nurkowaniu jest miejsce na zakręt.
	var run = launch(wing,0,10)
	while absf(run.f.trim)<deg_to_rad(165.0) and run.time_air<3.0 and not run.f.over:
		var old = run.f.angle
		run.step(DT,direction)
		max_nose = maxf(max_nose,absf(rad_to_deg(angle_difference(old,run.f.angle))))
	check(absf(run.f.trim)>=deg_to_rad(165.0), "Obrót przed puszczeniem steru")
	var heading = glide_heading(run)
	var held = launch(wing,0,10)
	for tick in roundi(run.time_air/DT)+1:
		held.step(DT,direction)
	var trim = run.f.trim
	run.step(DT)
	var turn = rad_to_deg(angle_difference(heading, glide_heading(run)))
	if run.rotor:
		var expected = ROTOR_RELEASE[run.wing.id][0 if direction < 0 else 1]
		check(absf(turn - expected) < 0.02, "Zmiana toru wirnika " + run.wing.id)
	else:
		max_release = maxf(max_release, absf(turn))
	# Ostatni krok z wciśniętą strzałką i pierwszy bez niej różnią się
	# kątem dzioba, ale oba liczą siły od tej samej poprzedniej orientacji.
	check(absf(held.f.vx-run.f.vx)+absf(held.f.vy-run.f.vy)<0.0001,"Puszczenie strzałki zmienia siły w locie")
	check(absf(angle_difference(glide_heading(held), glide_heading(run))) < 0.00001,"Nieciągły obrót po puszczeniu steru")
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
		var run = launch(2)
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

# Próbki z pliku Learn 2 Fly 2, tryb fabularny, rampa 0/0, bez silnika.
# Po 11 krokach z 33 Hz wciśnij strzałkę na 3 lub 33 kroki.
# Dodatni znak oznacza uniesienie dzioba. Porównujemy zmiany od
# chwili naciśnięcia, bo rampy mają inne kąty i prędkości startowe.
const SAMPLES = [
	# skrzydło, ster, krótko, sekunda, kierunek szybowania po sekundzie
	[0, 1, 5.628, 68.033, 0.0],
	[0,-1,-5.628,-67.620, 0.0],
	[2, 1,11.040,148.344,102.456],
	[2,-1,-11.028,-118.128,-87.131],
]

func pulse(run,seconds,steer,hz):
	var left = seconds
	while left>0.000001 and not run.f.over:
		var step = minf(1.0/hz,left)
		run.step(step,steer)
		left -= step
	check(left<0.000001,"Koniec lotu przed końcem pomiaru")

func response():
	for sample in SAMPLES:
		var wing = sample[0]
		var direction = sample[1]
		for hz in [33,60,120]:
			var tap = launch(wing)
			pulse(tap,11.0/33,0,hz)
			var start = tap.f.angle
			pulse(tap,3.0/33,direction,hz)
			var short = rad_to_deg(angle_difference(start,tap.f.angle))
			var label = "%s, ster %d, %d Hz" % [tap.wing.name,direction,hz]
			check(absf(short-sample[2])<0.4,"Krótka korekta "+label)
			var chosen = tap.f.angle
			pulse(tap,0.5,0,hz)
			check(is_equal_approx(chosen,tap.f.angle),"Samoczynny obrót "+label)
			pulse(tap,1.0/hz,-direction,hz)
			check(angle_difference(chosen,tap.f.angle)*direction<0,"Opóźniona zmiana kierunku "+label)
			var held = launch(wing)
			pulse(held,11.0/33,0,hz)
			var initial = Vector2(held.f.vx,held.air_y).angle()
			pulse(held,1.0,direction,hz)
			var long_turn = rad_to_deg(angle_difference(start,held.f.angle))
			var glide = rad_to_deg(angle_difference(initial,Vector2(held.f.vx,held.air_y).angle()))
			# Papier ma niewielką nośność, podczas gdy goły manekin w SWF
			# praktycznie nie steruje wektorem szybowania.
			check(absf(long_turn-sample[3])<2.2,"Przytrzymanie "+label)
			check(absf(glide-sample[4])<(6.0 if wing==0 else 3.5),"Kierunek lotu "+label)
			print("%s • 3/33 s %.3f° • 1 s %.3f° • wektor %.3f°" % [label,short,long_turn,glide])

func _initialize():
	ramp()
	response()
	manual_pitch()
	var base = energy(60)
	print("Prędkości po wyrównaniu • nurkowanie %.1f • poziom %.1f • wznoszenie %.1f m/s" % base)
	for hz in [30,120]:
		var speeds = energy(hz)
		for i in 3:check(absf(base[i]-speeds[i])<0.25,"Ster zależny od częstotliwości fizyki")
	for wing in Catalog.KIT[1].size():
		for direction in [-1,1]:
			steering(wing,direction)
	for engine in Catalog.KIT[2].size():
		throttle(engine)
	check(max_nose<=5.01,"Przeskok dzioba na starcie lub przy wyrównaniu")
	check(max_release<=4.2,"Skok kierunku lotu po puszczeniu steru")
	print("Maksymalna zmiana w jednej klatce przy 60 Hz • dziób %.2f° • szybowiec po puszczeniu %.2f° • błędy %d" % [max_nose,max_release,failures])
	quit(1 if failures else 0)
