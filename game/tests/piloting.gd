extends SceneTree

const World = preload("res://world/World.gd")
const Enemies = preload("res://enemies/Enemies.gd")

# Kontrola lotu bez renderowania, profilu gracza i zapisu na dysk.
const Sim = preload("res://flight/FlightSession.gd")
const DT = 1.0 / 60.0
var failures = 0

func check(ok, detail):
	if not ok:
		push_error(detail)
		failures += 1

func launch(wing=0):
	var run = Sim.new({"act":1,"gear":[0,wing,0,0],"levels":[0,0,0],"record":0,"cleared":0})
	for i in ceili(World.RAMP_TIME/DT):
		if run.f.ramp >= 1.0:
			break
		run.step(DT)
	check(run.f.ramp == 1 and run.f.x == 0.0, "Start z rampy")
	check(is_equal_approx(run.f.t,World.RAMP_TIME) and run.f.start_h==9.0, "Czas i wysokość na końcu rampy")
	return run

func fly(run, frames, steer=0.0):
	for i in frames:
		if run.f.over:
			break
		run.step(DT, steer)

func _height_and_approach():
	# Różnica jednego metra względem progu trafienia. Wyłączona asysta.
	for height in [39.0,41.0]:
		var encounter=Sim.new({"act":1,"gear":[1,2,1,0],"levels":[1,2,0],"record":0,"cleared":0,"assist":false})
		while encounter.f.ramp<1:encounter.step(DT)
		encounter.f.x=399.9
		encounter.f.vx=29
		encounter.f.y=height
		encounter.step(DT)
		check(encounter.f.power>=80 or encounter.hits>0,"Próba wysokości bez wystarczającej siły")
		check(encounter.hits==(1 if height<40 else 0),"Wysokość Pana Słomy")
	# Pełne loty na gotowych częściach. Bez ingerencji w pozycję lub paliwo.
	# Od wersji 20 obrys trafiamy przed słupkiem 400 m. Sprawdzamy
	# chwilę kontaktu, prędkość sprzed zderzenia i wynik całego lotu.
	for hz in [60, 144]:
		var farm = Sim.new({"act":1,"gear":[1,2,1,0],"levels":[1,2,0],"record":386,"cleared":0})
		var hit = {}
		for frame in 30 * hz:
			farm.step(1.0 / hz, 0.0, true)
			if hit.is_empty() and not farm.f.contact.is_empty():
				hit = farm.f.contact
			if farm.f.over:
				break
		check(farm.f.over and farm.hits == 1 and farm.last_force == 97, "Piąty lot i uderzenie w Pana Słomę")
		check(not hit.is_empty() and hit.foe.index == 0 and hit.broken, "Brak rozbicia Pana Słomy")
		if not hit.is_empty():
			var force = floori(Vector2(hit.vx, hit.vy).length() * 3.6)
			# Próbki pełnego lotu z v35 oraz niezależny pomiar styku obrysów.
			var expected = 392.98017 if hz == 60 else 392.89645
			var edge = Sim.Impact.surface(hit.foe, hit.y, hit.angle, hit.side, hit.at)
			check(hit.power == force and absf(hit.x - expected) < 0.005, "Siła i położenie przy pierwszym kontakcie")
			check(absf((hit.foe.x - hit.x) * World.TRACK_PIXELS - edge.x) < 0.5, "Trafienie poza obrysem Pana Słomy")
	_return_flight([3,14,12,11],[3,4,8],1000,52,-55,160)
	_return_flight([11,18,18,11],[10,10,10],World.SPACE_HEIGHT,72,-57,1200)
	var view = preload("res://view/FlightView.gd").new()
	for h in [20,100,500,1000,2500,World.SPACE_HEIGHT,7500]:
		var y=view.camera.lift(World.elevation(h))
		var delta=view.camera.lift(World.elevation(h+1))-y
		check(is_finite(y) and delta>=17.9 and delta<=34.1,"Ruch pionowy kamery przy %d m" % h)
	view.free()

func _return_flight(gear,levels,target,climb,descent,pull_up):
	var space=Sim.new({"act":1,"gear":gear,"levels":levels,"record":5800,"cleared":6})
	var dive=false
	var level=false
	for frame in 11000:
		if space.f.y>=target+20:dive=true
		if dive and space.f.y<=pull_up:level=true
		space.mouse_pitch=null if level else deg_to_rad(descent if dive else climb)
		space.step(DT,0.0,true,false,false,level)
		if space.f.over:break
	var results=space.results()
	check(results.altitude>=target and results.hits==1 and results.won,"Powrót z %d m, trafienie Faraona i meta" % target)
	print("Wysokość %d m • meta %d m • trafienia %d" % [results.altitude,results.distance,results.hits])

func _initialize():
	_height_and_approach()
	var idle = launch()
	fly(idle, 1000)
	var base = idle.results()
	check(idle.f.over and idle.f.soft, "Swobodny lot kończy się miękkim lądowaniem")
	check(base.airborne > 7.0 and base.airborne < 9.0, "Czas szybowania na starcie")
	check(base.duration - base.airborne > 0.8, "Osobny czas ślizgu")
	check(base.distance >= 105 and base.distance <= 115, "Dystans pierwszego lotu")
	var foe=idle.f.foes[0]
	check(base.distance<foe.x and foe.x<=Enemies.radar_distance(foe), "Pierwszy lot powinien pokazać przeciwnika jeszcze przed spotkaniem")

	_controls(base)
	_sea_and_reverse()
	_marker()
	print("Lot bez sterowania %d m / %.2f s  •  błędy %d" % [base.distance,base.airborne,failures])
	quit(1 if failures else 0)

func _controls(base):
	for direction in [1,-1]:
		var loop=launch()
		var upside=false
		for i in 240:
			loop.step(DT,direction)
			if absf(loop.f.angle)>deg_to_rad(170):
				upside=true
				check(loop.f.vx>0,"Podczas obrotu maszyna ma zachować pęd")
			if loop.f.spins>0:break
		check(upside and loop.f.spins==1 and 3.0<loop.time_air and loop.time_air<3.45,"Obrót na początkowym sprzęcie")
		print("Obrót %d° w %.2f s" % [360*direction,loop.time_air])
		loop.step(DT,0,false,false,false,true)
		fly(loop,1000)
		check(loop.f.soft and loop.f.spins==1 and loop.f.over,"Lądowanie po wyrównaniu")
		var two=launch()
		for i in 420:
			two.step(DT,direction)
			if two.f.spins==2 or two.f.over:break
		check(two.f.spins==2 and two.f.y>0,"Dwa pełne obroty bez puszczania klawisza")
	var partial=launch()
	fly(partial,70,1.0)
	partial.step(DT,0,false,false,false,true)
	check(partial.f.spins==0 and is_zero_approx(partial.roll_arc),"Wyrównanie nie zalicza sztucznego obrotu")
	var tap=launch()
	fly(tap,4,1.0)
	var selected=tap.f.trim
	fly(tap,50)
	check(is_equal_approx(tap.f.trim,selected) and absf(rad_to_deg(selected)-4.17)<0.2,"Krótka korekta steru i utrzymanie kąta")
	fly(tap,1000)
	check(tap.results().distance>base.distance+6,"Płaski lot ma wydłużać zasięg")
	var aim=launch()
	aim.mouse_pitch=deg_to_rad(11)
	fly(aim,30)
	aim.mouse_pitch=null
	fly(aim,12)
	check(is_equal_approx(rad_to_deg(aim.f.trim),11.0),"Kąt wybrany myszą")
	aim.step(DT,0,false,false,false,true)
	check(aim.f.trim > 0.0 and aim.f.trim < deg_to_rad(11),"S wyrównuje bez przeskoku")
	fly(aim,12)
	check(is_zero_approx(aim.f.trim),"S lub prawy przycisk wyrównuje lot")
	aim.f.trim=deg_to_rad(179)
	aim.mouse_pitch=deg_to_rad(-175)
	aim.step(DT)
	check(aim.f.trim<0 and aim.f.trim<deg_to_rad(-174),"Kursor wybiera krótszą drogę przez 180°")
	var hard=launch()
	hard.mouse_pitch=deg_to_rad(-55)
	fly(hard,500)
	check(hard.f.over and not hard.f.soft and not hard.report.is_empty(),"Strome uderzenie")
	var slow=launch(2)
	slow.mouse_pitch=deg_to_rad(55)
	for i in 300:
		slow.step(DT)
		if slow.f.stall:break
	check(slow.f.stall and slow.f.y>0,"Przeciągnięcie przy utracie prędkości")
	var near=launch()
	near.f.x=340.0
	near.f.y=55.0
	fly(near,20)
	check(near.f.guided,"Asysta w pobliżu przeszkody")
	fly(near,12,1.0)
	fly(near,40)
	check(not near.f.guided and is_zero_approx(near.guidance),"Asysta nadpisuje ręczny ster")
	var fast=launch()
	fast.f.vx=fast.max_speed*1.35
	var v=fast.f.vx
	fast.step(DT)
	check(fast.f.vx>fast.max_speed and fast.f.vx<v and fast.f.drag_pct>20,"Opór ponad limitem bez obcięcia prędkości")

func _sea_and_reverse():
	for kind in ["skip","dive","backwards"]:
		var cfg={"act":1,"gear":[11,17,16,11],"levels":[10,10,10],"record":0,"cleared":7}
		if kind=="backwards":
			cfg.gear=[1,2,13,0]
			cfg.levels=[1,4,0]
		var run=Sim.new(cfg)
		for frame in 11000:
			var level=false
			if kind=="skip":
				level=run.f.x<=2250 or run.skip_count>=2
				run.mouse_pitch=null if level else deg_to_rad(-8)
			elif kind=="dive" and run.f.x>2050:run.mouse_pitch=deg_to_rad(-65)
			elif kind=="backwards":run.mouse_pitch=deg_to_rad(177)
			run.step(DT,0,kind!="backwards" or run.time_air>1,false,false,level)
			if run.f.over:break
		var r=run.results()
		check(run.f.over,"Nieukończona próba "+kind)
		match kind:
			"skip":check(r.skips==2 and r.won,"Dwa odbicia od fal i powrót na trasę")
			"dive":check(r.depth>=10 and r.skips==0 and run.f.y==0,"Zanurzenie i wypłynięcie")
			"backwards":check(r.backwards>150 and r.distance==0,"Sterowanie i naliczanie lotu wstecz")

func _marker():
	var view=preload("res://view/FlightView.gd").new()
	view.f={x=400.0}
	var errors=0
	for zoom in [0.0,0.2,0.5,0.9,1.0]:
		view.origin=543.0-zoom*187
		for scale_dist in [1.0,1.4]:
			view.dist_scale=scale_dist
			view.hud.warning_range=clampf((13+zoom*94)*5,110,540)
			var last=0.0
			for i in range(-5400,5401):
				var d=i/10.0
				var pin=view.hud.pin_position(view, view.f.x + d)
				if pin.x<last-.0001 or pin.x>1208.0 or pin.x<72.0 or pin.y>730 or pin.y<525:errors+=1
				if pin.distance_to(Vector2(914,724))<57+67 or pin.distance_to(Vector2(1184,722))<89+67:errors+=1
				if absf(d)<=4.0 and absf(view.screen_x(view.f.x+d)-pin.x)>0.001:errors+=1
				last=pin.x
	check(errors==0,"Portret ucieka od celu lub zasłania przyrządy")
	view.free()
