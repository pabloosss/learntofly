extends SceneTree

const World = preload("res://world/World.gd")
const Catalog = preload("res://progression/Catalog.gd")

class Sessions extends "res://platform/Services.gd":
	var starts = 0
	var finishes = 0
	func begin_flight():
		super.begin_flight()
		starts += 1
	func end_flight():
		super.end_flight()
		finishes += 1

class FullDisk extends RefCounted:
	var writes = 0
	func inspect(_index):
		return {}
	func write(_index, _state, _backup):
		writes += 1
		return "Brak miejsca na dysku."

# Osobny profil w pamięci. Test nigdy nie zapisuje danych użytkownika.
class Pilot extends "res://Main.gd":
	func _ready():
		saving=false
		s=initial()
		meta.setup(self)
		s.motion=false
		s.audio=false
		set_physics_process(false)
		go("intro")

var u
var errors=0

func check(ok,why):
	if not ok:
		push_error(why)
		errors+=1

func _initialize():
	run.call_deferred()

func shortcut(key: Key, expected: String) -> void:
	var ev = InputEventKey.new()
	ev.keycode = key
	ev.pressed = true
	u._unhandled_key_input(ev)
	check(u.page==expected, "Oczekiwano ekranu %s, jest %s" % [expected, u.page])

func failed_write(action: Callable, label: String) -> void:
	var before = u.s.duplicate(true)
	var current = u.page
	var store = u.save_store
	var disk = FullDisk.new()
	u.save_store = disk
	u.saving = true
	u.save_slot = 0
	action.call()
	check(disk.writes==1 and u.save_slot==0, "Próba zapisu • "+label)
	check(u.s==before and u.page==current, "Cofnięcie operacji • "+label)
	check(is_instance_valid(u.toast) and u.toast.get_child(0).text=="Brak miejsca na dysku.", "Komunikat o błędzie • "+label)
	u.saving = false
	u.save_slot = -1
	u.save_store = store

func fly():
	u.go("flight")
	check(u.platform.starts==u.platform.finishes+1,"Brak pojedynczej aktywnej sesji")
	u._pause()
	var t=u.sim.f.t
	u._physics_process(1.0/60)
	check(t==u.sim.f.t,"Pauza nie zatrzymuje lotu.")
	u._pause()
	for i in range(36010):
		if u.page!="flight":break
		u.sim.step(1.0/60.0,0.0,true,false,true)
		if u.sim.f.over:
			u._land()
			check(u.platform.starts==u.platform.finishes,"Niedomknięta sesja po lądowaniu")
			return
	check(false,"Brak końca lotu")

func run():
	u=Pilot.new()
	u.platform=Sessions.new()
	root.add_child(u)
	await process_frame
	check(u.s.day==1 and u.page=="intro","Pierwsze uruchomienie")
	u._story_next()
	var before_abort = u.s.duplicate(true)
	u.go("flight")
	u.go("work")
	check(u.platform.starts==1 and u.platform.finishes==1 and u.s==before_abort,"Przerwany lot zmienił profil lub pozostawił sesję")
	shortcut(KEY_ESCAPE, "settings")
	shortcut(KEY_ESCAPE, "work")
	# Każda zakładka wraca do warsztatu jednym Esc, a cyfry i Tab działają wszędzie.
	for step in [[KEY_2,"expeditions"],[KEY_E,"tasks"],[KEY_E,"modes"],[KEY_E,"expeditions"],[KEY_3,"locker"],[KEY_E,"cargo"],
			[KEY_4,"shop"],[KEY_5,"player"],[KEY_Q,"stats"],[KEY_TAB,"team"],[KEY_TAB,"stats"],[KEY_F1,"help"],
			[KEY_ESCAPE,"stats"],[KEY_F10,"settings"],[KEY_ESCAPE,"stats"],[KEY_ESCAPE,"work"]]:
		shortcut(step[0],step[1])
	u.upgrade(0)
	check(u.s.cash==0 and u.s.levels[0]==0,"Zakup bez pieniędzy")
	var prior = u.s.duplicate(true)
	u.equip(0, 1)
	check(u.s==prior, "Nieudany zakup zmienił profil")
	u.s.cash=1000000
	failed_write(u._load_slot.bind(1), "utworzenie zapisu")
	failed_write(u._reset, "reset gry")
	failed_write(u.upgrade.bind(0), "rozbudowa rampy")
	failed_write(u.equip.bind(0,1), "zakup części")
	var maxed = u.s.duplicate(true)
	for slot in u.kit.size():
		var omega = u.kit[slot].find_custom(func(item):return item.id.begins_with("omega_"))
		check(omega>=0, "Brak części Omega w sekcji %d" % slot)
		if omega<0:continue
		u.equip(slot,omega)
		check(u.s==maxed, "Zakup z zamkniętego katalogu Omega")
	for i in Catalog.COSTS.size():
		var before_cash = u.s.cash
		for price in Catalog.COSTS[i]:
			check(u.Equipment.next_price(u.s,i)==price, "Cena kolejnego ulepszenia")
			check(u.Equipment.upgrade(u.s,i)==u.Equipment.Purchase.BOUGHT, "Ulepszenie")
			before_cash-=price
		u.upgrade(i)
		check(u.s.cash==before_cash and u.s.levels[i]==10, "Przekroczenie limitu ulepszenia")
	u.s=prior
	shortcut(KEY_SPACE, "flight")
	u.go("work")
	fly()
	check(u.page=="results" and u.s.day==2 and u.s.cash==81 and u.result.challenge_cash==20 and u.s.bp==10,"Pierwsza wypłata")
	u.after_results()
	u.equip(0,1)
	u.equip(0,0)
	u.equip(0,1)
	check(u.s.cash==46 and u.gear(0).id=="box","Ponowna zapłata za własny pojazd")
	u.go("work")
	var before=u.s.duplicate(true)
	u.duo=1
	fly()
	check(u.page=="ready" and u.duo==2,"Przekazanie klawiatury")
	fly()
	check(u.page=="results" and u.s==before and u.first.distance==u.result.distance,"Pojedynek")
	u.after_results()
	for screen in ["team","work","settings","saves","shop","help","tasks","medals","stats","player","locker","cargo","market","modes","work"]:
		u.go(screen)
		await process_frame
	u.s.levels=[10,10,10]
	u.s.gear=[11,17,16,11]
	u.s.cleared=6
	fly()
	check(u.s.act==1 and u.s.oasis_done and u.s.cleared==7 and u.s.epilogue and u.result.distance==6000,"Finał Aktu I")
	u.after_results()
	check(u.page=="ending","Brak finału")
	failed_write(u._story_next, "przeniesienie do przystani")
	u._story_next()
	check(u.page=="work" and not u.s.epilogue and u.s.act==2 and u.s.cash==0 and u.s.gear==[0,0,0,0],"Start w przystani")
	u.go("expeditions")
	u.switch_act(1)
	check(u.gear(0).id=="express" and u.s.levels==[10,10,10],"Powrót na farmę")
	u.go("expeditions")
	u.switch_act(2)
	await process_frame
	# Każdy dawny skrót do książki w przystani otwiera tę samą kategorię badań.
	for i in 4:
		u.go("catalog",i)
		check(u.page=="tree" and u.arg_now==i and u.study_index==u.s.gear[i],"Przejście do drzewka %d"%i)
		await process_frame
		u.open_research(i,u.s.gear[i],-3)
		check(u.page=="research" and u.study_index==u.s.gear[i],"Wzmocnienie na stronie modelu")
		shortcut(KEY_ESCAPE,"tree")
		shortcut(KEY_ESCAPE,"work")
	for screen in ["expeditions","tasks","base","shop","tree","research","work"]:
		u.go(screen)
		await process_frame
	fly()
	check(u.s.lab.pn.plank>0 and u.s.lab.free>0,"Brak PN za lot")
	u.open_research(0,0)
	failed_write(u.study_action.bind(0,0,0), "badanie ślizgów")
	u.study_action(0,0,0)
	failed_write(u.study_action.bind(0,0,0), "instalacja ślizgów")
	u.study_action(0,0,0)
	check("plank/0" in u.s.lab.fitted,"Badanie i montaż ślizgów")
	u.s.gear=[11,17,16,6]
	u.s.levels=[10,10,10]
	for slot in 4:
		var id = u.gear(slot).id
		u.s.owned.append(id)
		for j in 4:
			var key = u.Polar.module_key(id,j)
			u.s.lab.plans.append(key)
			u.s.lab.fitted.append(key)
	# Bez kompletu przeciwników meta odsyła po pominięty cel.
	u.s.south=5
	var short=u.Sim.new(u.s,u.Sim.BASE,{})
	short.f.x=World.POLAR_GOAL
	short._check_finish()
	check(short.f.over and not short.finish and "Lodowa twierdza" in short.report,"Biegun mimo pominiętego przeciwnika")
	u.s.south=6
	fly()
	check(u.s.finished and u.s.epilogue and u.result.distance==World.POLAR_GOAL,"Finał polarny")
	u.after_results()
	await process_frame
	failed_write(u._story_next, "finał polarny")
	u._story_next()
	check(u.s.finished and u.page=="work","Brak powrotu do rekordów")
	var before_space={"distance":0,"altitude":World.SPACE_HEIGHT-1,"speed":0,"duration":0,"won":false,"boss":false,"bp":0}
	u._award(before_space)
	check(12 not in u.s.badges,"Odznaka przed osiągnięciem kosmosu")
	before_space.altitude=World.SPACE_HEIGHT
	before_space.bp=0
	# Medale za łączną liczbę PB liczymy osobno.
	for id in [34,35]:
		if id not in u.s.badges:u.s.badges.append(id)
	u._award(before_space)
	u._award(before_space)
	check(12 in u.s.badges and before_space.bp==50,"Nagroda za kosmos musi być jednorazowa")
	var data=bytes_to_var(var_to_bytes(u.s))
	check(u.SaveSlots.valid(data) and data==u.s and not u.SaveSlots.valid({"version":1}),"Format zapisu")
	u.queue_free()
	await process_frame
	if errors==0:print("PASS  •  pierwsza gra, zakupy, 25 stron katalogu w przystani, pojedynek, oba finały i zapis")
	quit(1 if errors>0 else 0)
