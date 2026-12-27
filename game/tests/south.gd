extends SceneTree

## Przeciwnicy na trasie Aktu II: kolejność, ślady po ciosach, nagrody, zapis
## i rozdzielenie ich od polowań na morsy.
const Enemies = preload("res://enemies/Enemies.gd")
const Roster = preload("res://enemies/EnemyRoster.gd")
const World = preload("res://world/World.gd")
const SaveSlots = preload("res://saves/SaveSlots.gd")
const Route = preload("res://ui/Route.gd")

class Pilot extends "res://Main.gd":
	func _ready() -> void:
		saving = false
		s = initial()
		s.audio = false
		s.motion = false
		meta.setup(self)
		progress.setup(s)
		set_physics_process(false)

var u
var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

# Uderza w bieżący cel z podaną siłą i rozlicza lot tak jak gra.
func strike(force: int) -> Dictionary:
	u.go("flight")
	var sim = u.sim
	sim.f.ramp = 1.0
	sim.f.x = sim.Roster.current(sim.f).x-1.0
	sim.f.power = force
	sim._hit(sim.Roster.current(sim.f))
	if not sim.f.over:sim._end()
	u._land()
	return u.result

func _route() -> void:
	var last = 0
	for i in Enemies.POLAR.size():
		var foe = Enemies.POLAR[i]
		check(foe.x>last and foe.x<World.POLAR_GOAL,"Kolejność na trasie "+foe.name)
		check(ResourceLoader.exists("res://art/foe%d.webp"%foe.index),"Brak ilustracji "+foe.name)
		if i>0:
			var before = Enemies.POLAR[i-1]
			for key in ["power","cash","xp","bp","h","radar"]:check(foe[key]>before[key],"%s nie rośnie dla %s"%[key,foe.name])
		for boss in Enemies.BOSSES:check(absf(foe.x-boss.x)>400,"%s za blisko morsa"%foe.name)
		# Rekin i rozdymka stoją w wodzie, pozostali na lądzie lub lodzie.
		check(World.over_water(2,foe.x,1.0)==(foe.index in [11,12]),"Złe podłoże "+foe.name)
		last = foe.x

func _campaign() -> void:
	var s: Dictionary = u.s
	s.oasis_done = true
	s.cleared = 7
	u.Acts.travel(s,2)
	check(u.target().name=="Celnik Krab" and not Route.goal(u).known,"Pierwszy cel zdradzony przed lotem")
	var r = strike(60)
	check(s.south==0 and s.south_damage==60 and s.damage==0 and r.damage==60,"Ślad po słabym ciosie")
	check(u.target().power==50 and u.target().full_power==110,"Osłabiony cel")
	check(Route.goal(u).known,"Znany cel po spotkaniu")
	var cash = s.cash
	r = strike(50)
	check(s.south==1 and s.south_damage==0 and s.cleared==7,"Pokonany krab")
	check(r.hits==1 and not r.boss and s.cash-cash>=250 and s.kills==[0,0,0] and s.hearts==0,"Nagroda za cel trasy")
	check(SaveSlots.valid(s),"Zapis po pierwszym zwycięstwie")
	# Powracający cel nie płaci drugi raz i nie przesuwa kolejki.
	u.go("flight")
	check(u.sim.f.revisit.index==10 and u.sim.f.next==1,"Powrót pokonanego kraba")
	u.sim._hit(u.sim.f.revisit)
	check(u.sim.bonus_cash==0 and u.sim.f.revisit.is_empty() and u.sim.f.next==1 and not u.sim.f.over,"Druga nagroda za tego samego kraba")
	# Dwa cele w jednym locie.
	u.sim.f.power = 999
	u.sim._hit(Enemies.POLAR[1].merged({"power":1},true))
	u.sim._hit(Enemies.POLAR[2].merged({"power":1},true))
	u.sim._end()
	u._land()
	check(s.south==3 and u.result.hits==2,"Dwa cele w jednym locie")

func _hunt() -> void:
	var s: Dictionary = u.s
	s.boss_id = 0
	s.south_damage = 90
	check(u.target().name=="Pan Wąs","Polowanie ma pierwszeństwo")
	strike(1)
	check(s.south==3 and s.south_damage==90,"Przegrane polowanie zmienia trasę")
	var r = strike(9000)
	check(r.boss and s.kills[0]==1 and s.south==3 and s.south_damage==90,"Mors zaliczony jako cel trasy")
	s.boss_id = -1
	check(u.target().name=="Agent Pingwin" and u.target().power==390,"Powrót na trasę po polowaniu")

func _maps() -> void:
	for state in [[0,0.0],[3,7000.0],[6,24000.0]]:
		u.s.south = state[0]
		u.s.south_damage = 0
		u.s.polar = state[1]
		u.go("expeditions")
		for i in 6:
			var disc = u.find_child("Foe%d"%i,true,false)
			check(disc!=null,"Brak przeciwnika na mapie")
			if disc!=null:
				disc.pressed.emit()
				check(disc.accessibility_name==(Enemies.POLAR[i].name if Route.known(u.s,i) else "Nieznany cel"),"Podpis przeciwnika na mapie")
	check(u.target().is_empty(),"Cel po komplecie zwycięstw")
	u.s.act = 1
	check(u.target().is_empty(),"Cel z bieguna na farmie")
	u.s.act = 2

func _saves() -> void:
	var s: Dictionary = u.s.duplicate(true)
	var old = s.duplicate(true)
	old.erase("south")
	old.erase("south_damage")
	check(SaveSlots.valid(old),"Zapis sprzed v40")
	check(Roster.beaten(old)==0 and Roster.campaign_target(old).index==10,"Start trasy w starym zapisie")
	for bad in [[-1,0],[7,0],[6,5],[0,110],[0,-1],["1",0],[1.0,0]]:
		s.south = bad[0]
		s.south_damage = bad[1]
		check(not SaveSlots.valid(s),"Przyjęto zły zapis %s"%str(bad))

func run() -> void:
	u = Pilot.new()
	root.add_child(u)
	await process_frame
	_route()
	_campaign()
	_hunt()
	_maps()
	_saves()
	u.queue_free()
	await process_frame
	if failures==0:print("PASS  •  trasa Aktu II, sześciu przeciwników, polowania i zapis • %d kontroli"%checks)
	quit(1 if failures else 0)
