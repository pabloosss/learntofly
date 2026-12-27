extends SceneTree

## Uruchamia prawdziwe kroki Main i Sim od ostatniego metra przed Faraonem.
## Zamiast dotykać zapisu gracza, zliczamy zapisy i sprawdzamy ich zawartość.
class Pilot extends "res://Main.gd":
	var saves=[]
	func _ready():
		saving=false
		s=initial()
		meta.setup(self)
		progress.setup(s)
		s.motion=false
		s.audio=false
		s.assist=false
		s.levels=[10,10,10]
		s.gear=[11,17,16,11]
		s.cleared=6
		set_physics_process(false)

	func save_game():
		saves.append(s.duplicate(true))
		return true

const STEP=1.0/60.0
const ARRIVAL=preload("res://render/OasisArrival.gd")
var errors=0

func check(ok,why):
	if not ok:
		errors+=1
		push_error(why)

func _initialize():
	run.call_deferred()

func _space(u,echo=false):
	var ev=InputEventKey.new()
	ev.keycode=KEY_SPACE
	ev.pressed=true
	ev.echo=echo
	u._input(ev)

func _attempt(u,variant):
	var classic=variant=="classic"
	var missed=variant=="missed"
	if classic:u.modes.mode="classic"
	u.go("flight")
	var f=u.sim.f
	var pharaoh=u.foes.back()
	f.ramp=1.0
	f.t=62.0
	f.x=5999.9 if classic else pharaoh.x-.1
	f.y=pharaoh.h+100 if missed else 125.0
	f.vx=85.0
	u._physics_process(STEP)
	if not classic:
		check(u.sim.hits==(0 if missed else 1),"Nieprawidłowe trafienie Faraona")
		check(not f.arrival and not f.over and u.s.act==1 and u.saves.is_empty(),"Awans przy Faraonie przed dotarciem do oazy")
	for i in 600:
		if f.over:break
		if f.arrival or u.s.act!=1 or not u.saves.is_empty():
			check(false,"Przedwczesna scenka lub zapis na %s m"%f.x)
			return
		u._physics_process(STEP)
	check(f.over and f.x==6000,"Lot powinien zakończyć się na 6000 m")
	if not f.over:return
	if missed or classic:
		check(not f.arrival,"Scenka po ominięciu Faraona lub w trybie klasycznym")
		for i in 90:u._physics_process(STEP)
		check(u.page=="results" and u.s.act==1 and not u.s.epilogue,"Nieuprawnione przejście do aktu II")
		check(u.s.cleared==6 and u.saves.size()==1,"Ominięcie Faraona lub klasyk zmienia stan kampanii")
		check(u.result.get("won")==classic,"Błędny wynik lotu bez pokonania Faraona")
		return
	check(f.arrival and u.page=="flight","Brak scenki w chwili dotarcia do oazy")
	if not f.arrival or u.page!="flight":return
	check(u.s.act==1 and u.s.oasis_done and u.s.cleared==7 and u.s.epilogue and u.s.day==2,"Awans powinien nastąpić przed animacją")
	check(u.saves.size()==1 and u.saves[0]==u.s and u.SaveSlots.valid(u.s),"Brak pełnego zapisu na początku scenki")
	check(u.result.won and u.result.distance==6000 and u.result.hits==1,"Wynik finału aktu I")
	check(u.s.cash==u.result.cash and u.s.xp==u.result.xp and u.s.bp==u.result.bp,"Niepoprawna wypłata za Faraona")
	var awarded=u.s.duplicate(true)
	var report=u.result.duplicate(true)
	u._land(true)
	check(u.saves.size()==1 and u.s==awarded and u.result==report,"Ponowne zgłoszenie mety wypłaciło nagrody")
	_space(u)
	check(u.page=="flight","Spacja z końcówki lotu od razu przewinęła scenkę")
	for i in 30:u._physics_process(STEP)
	_space(u,true)
	check(u.page=="flight","Przytrzymanie spacji przewinęło scenkę")
	if variant=="space":
		_space(u)
	elif variant=="button":
		u.flight_button.pressed.emit()
	else:
		for i in ceili(ARRIVAL.DURATION/STEP)+1:
			if u.page!="flight":break
			u._physics_process(STEP)
		check(f.crash>=ARRIVAL.DURATION and f.crash<ARRIVAL.DURATION+STEP,"Błędna długość animacji")
	check(u.page=="results","Scenka nie przeszła do wyników")
	u._finish_arrival()
	u._physics_process(STEP)
	check(u.saves.size()==1 and u.s==awarded and u.result==report,"Zakończenie scenki naliczyło nagrody drugi raz")
	u.after_results()
	check(u.page=="ending","Po wynikach brakuje epilogu aktu I")

func run():
	for variant in ["full","space","button","missed","classic"]:
		var u=Pilot.new()
		root.add_child(u)
		_attempt(u,variant)
		u.queue_free()
		await process_frame
	if errors==0:print("PASS  •  Faraon, oaza, pełna scenka i dwa sposoby pomijania, jedna wypłata, lot nad celem i klasyk")
	quit(1 if errors else 0)
