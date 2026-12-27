extends SceneTree

const DATA=preload("res://Data.gd")
const META=preload("res://Meta.gd")
const SIM=preload("res://Sim.gd")
const VIEW=preload("res://FlightView.gd")
const DT=1.0/60
var checks=0
var errors=0

func check(ok,msg):
	checks+=1
	if not ok:
		if errors<10:push_error(msg)
		errors+=1

class RivalCounter extends "res://FlightView.gd":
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
		"levels":[10,10,10],"record":0,"cleared":foe.index,"voyages":50,"polar":0,"assist":false}
	var sim=SIM.new(state,SIM.BASE,foe if foe.index==7 else {})
	var f=sim.f
	f.t=15.0
	f.ramp=1.0
	f.vx=side*(15 if weak else 83)
	f.y=12.0
	f.angle=PI if side<0 else 0
	f.trim=f.angle
	var surface=SIM.Impact.surface(foe,f.y,f.angle,side,f.t)
	f.x=foe.x-side*(surface.x/DATA.TRACK_PIXELS+.02)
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
		var separation=side*(foe.x-hit.x)*DATA.TRACK_PIXELS
		var edge=SIM.Impact.surface(foe,hit.y,hit.angle,side,hit.at)
		check(separation>0 and absf(separation-edge.x)<.4,foe.name+" niedokładny styk")
		check(not weak or sim.chipped==(hit.power if foe.index<7 else 0),"Obrażenia na kolejny lot")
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
	v.scale_x=DATA.TRACK_PIXELS
	var idx=foe.get("art_id",foe.index)
	check(v.impact.profiles[idx].size()==120,foe.name+" brak obwiedni")
	for height in [0,5,14,foe.h*.5,foe.h-3,foe.h,foe.h+5]:
		v.f.y=height
		v.f.angle=height*.4
		v.ground=v.actor.y+32+v._elevation(height)
		var prev=0.0
		for distance in [55,23,9,4,1,.1,0,-1,-9]:
			v.f.x=foe.x-side*distance
			v.landscape.locate(v)
			var x=v._boss_x(foe.x)
			check(absf(x-v.landscape.project(foe.x,1.0))<.001,foe.name+" odjechał od gruntu")
			if distance!=55:check(side*(x-prev)<0,foe.name+" zmienił kierunek")
			prev=x

func _journeys():
	for boss in META.BOSSES:
		var state={"act":2,"gear":[11,17,16,11],"levels":[10,10,10],"record":6000,"cleared":7,"voyages":200,"polar":0}
		var sim=SIM.new(state,SIM.BASE,boss)
		var f=sim.f
		var path=[]
		check(f.scale_dist==1 and f.x==0 and f.foes.size()==1,"Start wyprawy z morsem")
		for i in 11400:
			sim.step(DT,0,true,false,true)
			if not path.size() or f.x>=path[-1]+100:path.append(f.x)
			if f.over:break
		check(sim.defeated and f.x==f.contact.x and f.x<boss.x and f.x>boss.x-16 and f.oasis_at>0 and not f.arrival,"Brak morsa za oazą "+boss.name)
		check(f.x>DATA.ICE_SHORE and sim.results().hits==1 and path.size()>70,"Skrót na lodowiec")
	for voyages in [0,10,12000]:
		var state={"act":2,"gear":[1,2,0,0],"levels":[0,0,0],"record":6000,"cleared":7,"voyages":voyages,"polar":0}
		for meters in [2050,2300,4500,5999.9,6050,6540,7150]:
			var sim=SIM.new(state)
			var f=sim.f
			f.x=DATA.map_m(meters,f.scale_dist)
			check(is_equal_approx(sim.results().raw,float(meters)),"Premia za nierzeczywisty dystans")
			if meters<=6000:check(f.x==meters,"Mnożnik przed oazą")
			sim._touch_down()
			check(f.submerged==(meters in [2300,6540]),"Zła powierzchnia dla %d m"%meters)
		var run=SIM.new(state)
		var f=run.f
		f.ramp=1
		f.t=8.0
		f.x=5999.92
		f.vx=17
		run.step(DT)
		check(f.x>6000 and not f.over and f.oasis_at>0 and is_equal_approx(run.results().raw,5999.92+DT*f.vx),"Przeskok na granicy oazy")

func run():
	var v=VIEW.new()
	root.add_child(v)
	for foe in DATA.FOES+META.BOSSES:
		_after_recoil(foe)
		for side in [1.0,-1.0]:
			_crossings(foe,side)
			_alignment(v,foe,side)
	_journeys()
	v.queue_free()
	await process_frame
	print("Zderzenia i wyprawy • 10 celów, oba kierunki, nurkowanie, loty do trzech morsów • %d kontroli, błędy %d"%[checks,errors])
	quit(1 if errors else 0)
