extends SceneTree

const Catalog = preload("res://progression/Catalog.gd")
const Enemies = preload("res://enemies/Enemies.gd")

const SIM=preload("res://flight/FlightSession.gd")
const VIEW=preload("res://view/FlightView.gd")
const World = preload("res://world/World.gd")
const DT=1.0/60
var checks=0
var errors=0

func check(ok,msg):
	checks+=1
	if not ok:
		if errors<10:push_error(msg)
		errors+=1

class RivalCounter extends "res://view/FlightView.gd":
	var count=0
	func _enemy(_foe,_where):
		count+=1

func _after_recoil(foe):
	var v=RivalCounter.new()
	var sim=_run_at(foe,1.0,true)
	sim.step(DT)
	v.f=sim.f
	v.enemy=foe
	v.actor=Vector2(490,350)
	v.origin=490
	v.dist_scale=1
	v.ground=820
	for age in [.84,1.0,1.20]:
		v.clock=v.f.t+age
		v.count=0
		v.impact.scene(v)
		check(v.count==1,foe.name+" musi zostać do końca odbicia")
	v.free()

func _initialize():
	run.call_deferred()

func _run_at(foe,side,weak):
	var state={"act":1 if foe.index<7 else 2,"gear":[11,17,16,0 if weak else 11],
		"levels":[10,10,10],"record":0,"cleared":mini(foe.index,7),"south":maxi(0,foe.index-10),"voyages":50,"polar":0,"assist":false}
	var sim=SIM.new(state,SIM.BASE,foe if foe.index==7 else {})
	var f=sim.f
	f.t=15.0
	f.ramp=1.0
	f.vx=side*(15.0 if weak else 83.0*maxf(1.0,foe.power/700.0))
	f.y=12.0
	f.angle=PI if side<0 else 0
	f.trim=f.angle
	var surface=SIM.Impact.surface(foe,f.y,f.angle,side,f.t)
	f.x=foe.x-side*(surface.x/World.TRACK_PIXELS+.02)
	return sim

func _crossings(foe,side):
	for weak in [true,false]:
		var sim=_run_at(foe,side,weak)
		var f=sim.f
		var expected=f.next+int(not weak)
		sim.step(DT)
		var hit=f.contact
		check(not hit.is_empty(),foe.name+" bez zdarzenia")
		if hit.is_empty():continue
		check(hit.side==side and hit.broken!=weak and hit.foe.name==foe.name,foe.name+" nieprawidłowy kierunek")
		check(f.next==expected and sim.hits==int(not weak),foe.name+" liczba trafień")
		check(f.over==(weak or foe.index==7),foe.name+" zatrzymanie")
		check(not f.over or is_equal_approx(f.x,hit.x),foe.name+" przesunięcie po uderzeniu")
		var separation=side*(foe.x-hit.x)*World.TRACK_PIXELS
		var edge=SIM.Impact.surface(foe,hit.y,hit.angle,side,hit.at)
		check(separation>0 and absf(separation-edge.x)<.4,foe.name+" niedokładny styk")
		check(not weak or sim.chipped==(hit.power if foe.index!=7 else 0),"Obrażenia na kolejny lot")
		for _step in 49:sim.step(DT)
		check(sim.hits==int(not weak) and f.next==expected,"Podwójne trafienie")
		check(f.over!=f.contact.is_empty(),"Nieprawidłowy czas zdarzenia")
	# Jeden krok może przeciąć cały cel. Przelot wyżej nie daje punktów.
	var probe=_run_at(foe,side,false).f
	probe.x=foe.x+side*24
	probe.y=foe.h+.01
	var begin=foe.x-side*24
	check(SIM.Impact.crossing(foe,begin,probe.y,probe.angle,probe,DT).is_empty(),"Lot nad "+foe.name)
	probe.y=foe.h*.5
	var dive=SIM.Impact.crossing(foe,begin,foe.h+2,probe.angle,probe,DT)
	check(not dive.is_empty() and dive.y<=foe.h and dive.side==side,"Nurkowanie przez "+foe.name)

func _alignment(v,foe,side):
	v.f=_run_at(foe,side,true).f
	v.origin=500.0
	v.actor=Vector2(500,350)
	v.dist_scale=1.0
	var idx=foe.get("art_id",foe.index)
	check(SIM.Impact.profiles[idx].size()==120,foe.name+" brak obwiedni")
	for height in [0,5,14,foe.h*.5,foe.h-3,foe.h,foe.h+5]:
		v.f.y=height
		v.f.angle=height*.4
		v.ground = v.actor.y + World.pilot_height(height)
		var prev=0.0
		for distance in [55,23,9,4,1,.1,0,-1,-9]:
			v.f.x=foe.x-side*distance
			v.landscape.locate(v)
			var x=v.screen_x(foe.x)
			check(absf(x-v.landscape.project(foe.x,1.0))<.001,foe.name+" odjechał od gruntu")
			if distance!=55:check(side*(x-prev)<0,foe.name+" zmienił kierunek")
			prev=x

func _fragments(v, foe):
	var sim = _run_at(foe, 1.0, false)
	sim.step(DT)
	var hit = sim.f.contact
	if hit.is_empty():
		check(false, "Brak kontaktu w próbie odłamków")
		return
	v.f = sim.f
	var fx = v.impact
	fx._capture(v, hit)
	var idx = foe.get("art_id", foe.index)
	fx._prepare_fragments(v, hit, idx)
	check(fx._shards.size() == 20, "Niepełna siatka odłamków")
	var first = fx._shards[0]
	fx._prepare_fragments(v, hit, idx)
	check(is_same(first, fx._shards[0]), "Ponowne budowanie siatki w tej samej animacji")
	for piece in fx._shards:
		for i in 4:
			var expected = (piece.uv[i] - Vector2(0.5, 0.5)) * fx.size
			check((piece.offset + piece.vertices[i]).distance_to(expected) < 0.001, "Odłamek poza ilustracją")
	var mark = Vector2(v.screen_x(hit.x), v.ground - World.pilot_height(hit.y)) + hit.point
	check(fx.touch.distance_to(mark) < 0.001, "Efekt poza punktem trafienia")


func _journeys():
	for boss in Enemies.BOSSES:
		var state={"act":2,"gear":[11,17,16,11],"levels":[10,10,10],"record":6000,"cleared":7,"voyages":200,"polar":0}
		var effects=SIM.BASE.duplicate()
		effects.lift=1.9
		effects.speed=1.5
		var sim=SIM.new(state,effects,boss)
		var f=sim.f
		var path=[]
		check(f.scale_dist==1 and f.x==0 and f.foes.size()==1,"Start wyprawy z morsem")
		for i in 21000:
			sim.step(DT,0,true,false,true)
			if not path.size() or f.x>=path[-1]+100:path.append(f.x)
			if f.over:break
		check(sim.defeated and f.x==f.contact.x and f.x<boss.x and f.x>boss.x-16 and f.revisit.is_empty() and not f.arrival,"Brak morsa na trasie "+boss.name)
		check(f.x>World.ICE_SHORE and sim.results().hits==1 and path.size()>int(boss.x/108),"Skrót na lodowiec")
	for voyages in [0,10,12000]:
		var state={"act":2,"gear":[1,2,0,0],"levels":[0,0,0],"record":6000,"cleared":7,"voyages":voyages,"polar":0}
		for meters in [2050,2300,4500,5999.9,6050,6540,7150]:
			var sim=SIM.new(state)
			var f=sim.f
			f.x=World.map_m(meters,f.scale_dist)
			check(is_equal_approx(sim.results().raw,float(meters)),"Premia za nierzeczywisty dystans")
			check(f.x==meters,"Nieoczekiwany mnożnik")
			sim._touch_down()
			check(f.submerged==(meters in [2050,2300]),"Zła powierzchnia dla %d m"%meters)
		var run=SIM.new(state)
		var f=run.f
		f.ramp=1
		f.t=8.0
		f.x=5999.92
		f.vx=17
		run.step(DT)
		check(f.x>6000 and not f.over and is_equal_approx(run.results().raw,5999.92+DT*f.vx),"Przeskok w locie na południe")

func _returning_foes():
	var state = {"act": 1, "gear": [1, 2, 1, 0], "levels": [1, 2, 0],
		"record": 386, "cleared": 1, "damage": 17, "assist": false}
	var repeat = SIM.new(state)
	var direct = SIM.new(state)
	var fresh = SIM.new(state, SIM.BASE, {}, false, true)
	var duel = SIM.new(state, SIM.BASE, {}, true)
	var base = Enemies.FOES[1]
	check(repeat.f.foes[1].power == base.power - 17, "Brak zapisanych obrażeń")
	check(repeat.f.foes[1].full_power == base.power, "Błędna maksymalna wytrzymałość")
	check(fresh.f.foes[1].power == base.power and fresh.f.next == 0, "Obrażenia z kampanii przeszły do serii")
	check(duel.f.foes.is_empty() and duel.f.revisit.is_empty(), "Cele w pojedynku")
	# Identyczny lot z powracającym celem i bez niego. Zderzenie ma jedynie
	# odtworzyć efekt. Nie przyznaje nagrody, nie zużywa ładunku i nie hamuje.
	direct.f.revisit = {}
	for i in 144 * 30:
		repeat.step(1.0 / 144, 0, true)
		direct.step(1.0 / 144, 0, true)
		if repeat.f.over:
			break
	check(repeat.f.over and direct.f.over, "Niedokończona próba powrotu")
	check(repeat.hits == 1 and repeat.results().hits == 0 and repeat.f.next == 1, "Podwójne zaliczenie celu")
	check(repeat.f.revisit.is_empty(), "Cel został po ponownym trafieniu")
	check(repeat.f.x == direct.f.x and repeat.f.vx == direct.f.vx, "Powracający cel zmienił pęd")
	var a = repeat.results()
	var b = direct.results()
	check(a.cash == b.cash and a.xp == b.xp and a.bp == b.bp and a.damage == b.damage, "Druga wypłata za pokonany cel")


func _spent_loadout():
	var state = {"act": 1, "gear": [0, 0, 0, 0], "levels": [0, 0, 0], "record": 0, "cleared": 0}
	for slot in Catalog.KIT[3].size():
		if Catalog.KIT[3][slot].flat <= 0:
			continue
		state.gear[3] = slot
		var sim = SIM.new(state)
		var before = sim.f.duplicate()
		sim.f.power = Enemies.FOES[0].power
		sim._hit(Enemies.FOES[0])
		check(before.gear[3] == Catalog.KIT[3][slot].art, "Zniknięcie ładunku przed kontaktem")
		check(sim.spent and sim.f.gear[3] == "none", "Brak zużycia ładunku")


func _scaled_contact():
	# Polowania mają obecnie skalę ×1. Sprawdzamy też samą geometrię
	# przy mnożniku, by wczesne odrzucanie nie obcinało zasięgu kolizji.
	# Pierwszy mors stoi przed granicą starego mnożnika, pozostali za nią.
	# Dodatkowy cel kontrolny leży dokładnie na granicy.
	var boundary = Enemies.BOSSES[0].duplicate()
	boundary.x = World.OASIS
	for foe in Enemies.BOSSES + [boundary]:
		for side in [1.0, -1.0]:
			var f = _run_at(foe, side, false).f
			var distance = f.x - foe.x
			for scale_factor in [1.0, 10.0, 100.0]:
				f.scale_dist = scale_factor
				var target_m = World.track_m(foe.x, scale_factor)
				var start_m = target_m + distance
				var start = World.map_m(start_m, scale_factor)
				f.x = World.map_m(start_m + side * 0.1, scale_factor)
				var hit = SIM.Impact.crossing(foe, start, f.y, f.angle, f, DT)
				check(not hit.is_empty() and hit.side == side, "Pominięta kolizja po zmianie skali")
				if not hit.is_empty():
					var dx = World.track_m(hit.x, scale_factor) - target_m
					check(absf(dx - distance - side * 0.02) < 0.002, "Inne miejsce trafienia po zmianie skali")


func run():
	# Seria w tle i widok uruchomiony jako pierwszy mają identyczne obrysy.
	for foe in Enemies.FOES + Enemies.BOSSES + Enemies.POLAR:
		SIM.Impact.surface(foe, 12.0, 0.0, 1.0, 10.0)
	var standalone = SIM.Impact.profiles.duplicate()
	SIM.Impact.profiles.clear()
	var v=VIEW.new()
	root.add_child(v)
	for idx in standalone:
		check(standalone[idx] == SIM.Impact.profiles[idx], "Inny obrys poza widokiem dla celu %d" % idx)
	for foe in Enemies.FOES+Enemies.BOSSES+Enemies.POLAR:
		_after_recoil(foe)
		_fragments(v, foe)
		for side in [1.0,-1.0]:
			_crossings(foe,side)
			_alignment(v,foe,side)
	_journeys()
	_returning_foes()
	_scaled_contact()
	_spent_loadout()
	v.queue_free()
	await process_frame
	print("Zderzenia i wyprawy • 16 celów, oba kierunki, nurkowanie, loty do trzech morsów • %d kontroli, błędy %d"%[checks,errors])
	quit(1 if errors else 0)
