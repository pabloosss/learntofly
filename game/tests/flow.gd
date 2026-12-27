extends SceneTree

const World = preload("res://world/World.gd")
const Catalog = preload("res://progression/Catalog.gd")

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

func fly():
	u.go("flight")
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
			return
	check(false,"Brak końca lotu")

func run():
	u=Pilot.new()
	root.add_child(u)
	await process_frame
	check(u.s.day==1 and u.page=="intro","Pierwsze uruchomienie")
	u._story_next()
	u.upgrade(0)
	check(u.s.cash==0 and u.s.levels[0]==0,"Zakup bez pieniędzy")
	var prior = u.s.duplicate(true)
	u.equip(0, 1)
	check(u.s==prior, "Nieudany zakup zmienił profil")
	u.s.cash=1000000
	var maxed = u.s.duplicate(true)
	for slot in u.kit.size():
		u.equip(slot,u.Equipment.part_order(slot).back())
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
	u.start()
	check(u.page=="ready","Brak planu")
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
	for screen in ["team","work","settings","reset","bonus","help","challenges","medals","player","relics","work"]:
		u.go(screen)
		await process_frame
	u.s.levels=[10,10,10]
	u.s.gear=[11,17,16,11]
	u.s.cleared=6
	fly()
	check(u.s.act==1 and u.s.oasis_done and u.s.cleared==7 and u.s.epilogue and u.result.distance==6000,"Finał Aktu I")
	u.after_results()
	check(u.page=="ending","Brak finału")
	u._story_next()
	check(u.page=="work" and not u.s.epilogue and u.s.act==2 and u.s.cash==0 and u.s.gear==[0,0,0,0],"Start w przystani")
	u.go("acts")
	u.switch_act(1)
	check(u.gear(0).id=="express" and u.s.levels==[10,10,10],"Powrót na farmę")
	u.go("acts")
	u.switch_act(2)
	await process_frame
	var catalog_pages=0
	for i in range(4):
		var per_page=4.0 if i==1 else 3.0
		for j in range(ceili(u.kit[i].size()/per_page)):
			u.last_page=j
			u.go("catalog",i)
			check(u.last_page==j,"Niewłaściwa strona katalogu")
			catalog_pages+=1
			await process_frame
	check(catalog_pages==23,"Liczba stron katalogu")
	for screen in ["expeditions","tasks","contracts","bosses","enchant","ready","work"]:
		u.go(screen)
		await process_frame
	fly()
	check(u.s.lab.pn.plank>0 and u.s.lab.free>0,"Brak PN za lot")
	u.open_research(0,0)
	u.study_action(0,0,0)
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
	fly()
	check(u.s.finished and u.s.epilogue and u.result.distance==World.POLAR_GOAL,"Finał polarny")
	u.after_results()
	await process_frame
	u._story_next()
	check(u.s.finished and u.page=="work","Brak powrotu do rekordów")
	var before_space={"distance":0,"altitude":World.SPACE_HEIGHT-1,"speed":0,"duration":0,"won":false,"boss":false,"bp":0}
	u._award(before_space)
	check(12 not in u.s.badges,"Odznaka przed osiągnięciem kosmosu")
	before_space.altitude=World.SPACE_HEIGHT
	before_space.bp=0
	u._award(before_space)
	u._award(before_space)
	check(12 in u.s.badges and before_space.bp==50,"Nagroda za kosmos musi być jednorazowa")
	var data=bytes_to_var(var_to_bytes(u.s))
	check(u.SaveSlots.valid(data) and data==u.s and not u.SaveSlots.valid({"version":1}),"Format zapisu")
	u.queue_free()
	await process_frame
	if errors==0:print("PASS  •  pierwsza gra, zakupy, 23 strony katalogu, pojedynek, oba finały i zapis")
	quit(1 if errors>0 else 0)
