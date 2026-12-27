extends SceneTree

const World = preload("res://world/World.gd")

# Osobne testy kierunku szybowania i prędkości względem ziemi.
# Wszystkie próby startują z rampy i używają wyłącznie sterowania gracza.
const Sim = preload("res://flight/FlightSession.gd")
var failures=0
var checks=0

func check(ok,why):
	checks+=1
	if not ok:
		if failures<8:push_error(why)
		failures+=1

func launch(wing,dt,height=10,car=0):
	var run=Sim.new({"act":1,"gear":[car,wing,0,0],"levels":[0,height,0],"record":0,"cleared":0,"assist":false},Sim.BASE,{},true)
	for i in ceili(World.RAMP_TIME/dt):run.step(dt)
	check(run.f.ramp==1.0,"Próba nie wystartowała")
	return run

func glide(run):
	return Vector2(run.f.vx,run.air_y).angle()

func tap(wing,hz):
	var dt=1.0/hz
	var run=launch(wing,dt,0,11 if wing==18 else 0)
	for i in roundi(hz/3.0):run.step(dt)
	for i in roundi(.10*hz):run.step(dt,1)
	var angle=run.f.angle
	for i in roundi(.10*hz):run.step(dt)
	var direction=rad_to_deg(glide(run))
	check(is_equal_approx(angle,run.f.angle),"Samoczynna zmiana kąta po zwolnieniu")
	if wing==0:
		check(direction>2.4 and direction<3.1,"Papier za wolno lub za szybko reaguje na drobną korektę")
	elif wing==18:
		check(direction>9.0 and direction<13.0,"Brak bezwładności przy dużej prędkości")
	for i in roundi(.8*hz):run.step(dt)
	check(rad_to_deg(glide(run))>direction,"Skrzydło nie dokończyło manewru po puszczeniu")
	if hz==60:print("%s • po 100 ms nacisku i 100 ms lotu • dziób %.2f° • szybowanie %.2f°"%[run.wing.name,rad_to_deg(angle),direction])

func arc(wing,hz):
	var dt=1.0/hz
	var run=launch(wing,dt)
	run.mouse_pitch=deg_to_rad(-145.0)
	for i in roundi(hz*1.5):run.step(dt)
	run.mouse_pitch=null
	check(run.f.vx<0.0,"Przygotowanie nawrotu")
	var first=0.0
	for i in hz:
		var old=glide(run)
		run.step(dt,0,false,false,false,i==0)
		var change=absf(rad_to_deg(angle_difference(old,glide(run))))
		check(change<=300.01*dt,"Nagły skok wektora lotu przy S")
		if i==0:first=change
		if i+1==roundi(hz*.1):
			check(run.f.vx<0.0 and cos(run.f.angle)<0.0,"Wyrównanie przełączyło kierunek przed obrotem")
			if hz==60:print("%s • S przy −145° • pierwszy krok %.2f° • po 100 ms vx %.2f m/s"%[run.wing.name,first,run.f.vx])
	check(not run.f.over and run.f.vx>0 and absf(rad_to_deg(glide(run)))<5.0,"Brak wyjścia z łuku")
	check(run.f.spins==0 and is_zero_approx(run.f.trim),"S nalicza obrót")

func recover(hz):
	var dt=1.0/hz
	var run=launch(2,dt)
	run.mouse_pitch=deg_to_rad(65.0)
	for i in roundi(hz*4.0/3.0):run.step(dt)
	check(run.f.stall,"Brak przeciągnięcia przy stromym wznoszeniu")
	var start=run.f.y
	run.mouse_pitch=0.0
	for i in 3*hz:
		run.step(dt)
		check(run.f.vy<0 and run.f.y<start,"Skrzydło bez napędu zyskało wysokość po przeciągnięciu")
		check(not run.f.boost,"Dodatkowy ciąg podczas szybowania")
	check(not run.f.stall and run.f.vx>6 and run.f.vy> -9.0,"Po przeciągnięciu brak odzyskania sterowności")
	if hz==60:print("Latawiec • po 3 s wyprowadzania • vx %.2f • vy %.2f m/s"%[run.f.vx,run.f.vy])

func _initialize():
	for hz in [30,60,120]:
		tap(0,hz)
		tap(18,hz)
		arc(2,hz)
		arc(18,hz)
		recover(hz)
	print("Szybowanie • %d kontroli przy 30, 60 i 120 Hz • błędy %d"%[checks,failures])
	quit(1 if failures else 0)
