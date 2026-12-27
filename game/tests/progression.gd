extends SceneTree

const World = preload("res://world/World.gd")

# Profil tylko w pamięci. Wyniki syntetyczne sprawdzają księgowanie,
# a rzeczywisty lot weryfikuje przekazanie bonusów z warsztatu do symulacji.
class Pilot extends "res://Main.gd":
	func _ready():
		saving=false
		s=initial()
		meta.setup(self)
		s.motion=false
		s.audio=false
		set_physics_process(false)

var u
var errors=0

func check(ok,why):
	if not ok:
		push_error(why)
		errors+=1

func _initialize():
	run.call_deferred()

func _receipt():
	return {"distance":100,"altitude":10,"duration":10,"airborne":9.9,"speed":59,
		"won":false,"boss":false,"bp":0,"cash":65,"boosted":true}

func run():
	u=Pilot.new()
	root.add_child(u)
	await process_frame
	var p=u.progress
	# Zapis sprzed wprowadzenia dziennika zachowuje zakupy oraz odznaki.
	var old=u.s.duplicate(true)
	for name in ["perks","trials","journey","ramp_angle"]:
		old.erase(name)
	old.bonus=[0,1,2,3,4]
	old.badges=[0,1,2]
	old.day=9
	old.best=[400,35,10,160]
	check(u.SaveSlots.valid(old),"Brak zgodności ze starym zapisem")
	p.setup(old)
	var mods=u.meta.effects(u)
	p.effects(old,mods)
	check(old.journey.days==8 and old.journey.metres==400 and old.badges==[0,1,2],"Migracja rekordów")
	check(mods.pay==1.2 and mods.speed==1.05 and mods.lift==1.08 and mods.power==1.1 and mods.fuel==1.15,"Migracja bonusów")
	var s=u.s
	p.setup(s)
	var r=_receipt()
	u._award(r)
	check(s.trials==[0,5] and r.challenge_cash==20 and r.cash==85 and r.bp==10,"Pomyłka w nagrodach za pierwszy lot")
	check(15 not in s.trials,"Dobieg nie jest czasem w powietrzu")
	u._award(r)
	check(s.journey.days==1 and s.journey.metres==100 and r.bp==10 and r.cash==85,"Podwójna nagroda po ponownym sprawdzeniu lotu")
	s.bp+=r.bp
	var again=_receipt()
	u._award(again)
	check(again.challenge_cash==0 and again.bp==0 and s.journey.days==2,"Powtórne przyznanie zaliczonego wyzwania")
	p.buy(u,2)
	p.buy(u,2)
	check(s.perks[2]==1 and s.bp==0,"Sklep dopuszcza zakup bez PB")
	u.go("flight")
	check(is_equal_approx(u.sim.buffs.drag,0.9),"Opór nie trafia do symulacji")
	u.duo=1
	u.go("flight")
	check(u.sim.buffs.get("drag",1.0)==1.0,"Premia wpływa na pojedynek")
	u.duo=0
	u.go("work")
	s.cleared=7
	s.cash=25000
	s.day=9
	for i in range(150):
		r=_receipt()
		r.merge({"distance":10000,"altitude":World.SPACE_HEIGHT,"airborne":90,"speed":360,"spins":2,"kicked":true,
			"inverted":2.1,"skips":2,"depth":11,"backwards":160,"combo":5 if i<25 else 0,
			"boosted":false,"won":i==0 or i==3,"boss":i==2},true)
		if i==1:
			s.oasis_done=true
			u.Acts.travel(s,2)
			s.cash=25000
			s.polar=10000
		u._award(r)
		s.bp+=r.bp
	check(s.trials.size()==35,"Brak kompletu 35 wyzwań")
	u.modes.mode="classic"
	u.modes.sheet(s).won=true
	u.modes.mode="arcade"
	for slot in 3:
		u.modes.slot=slot
		u.modes.sheet(s).score=[2500,5000,5000][slot]
	u.modes.mode=""
	var played={"bp":50}
	var past=s.bp
	p.mode_award(s,played)
	p.mode_award(s,played)
	check(s.bp==past+50 and played.bp==100 and played.unlocks.size()==2,"Jednorazowe medale Arcade i klasycznego")
	check(s.badges.size()==49 and 49 not in s.badges,"Nieprawidłowa liczba automatycznych medali")
	u.go("medals")
	var secret=s.bp
	u.rewards._medal_info(u,null,49,true)
	check(s.badges.size()==50 and s.bp==secret+10,"Ukryty medal")
	# Od v33 PB zostają wspólne, lecz zakupy i ich efekty obowiązują na farmie.
	var balance = s.bp
	var perks = s.perks.duplicate()
	p.buy(u,0)
	var empty = {}
	p.effects(s,empty)
	check(s.bp==balance and s.perks==perks and empty.is_empty(), "Bonusy w przystani")
	check(not p.omega(s) and p.day(s)==s.day, "Kalendarz lub Omega w Akcie II")
	u.Acts.travel(s,1)
	check(s.day==9 and s.cash==25000, "Powrót do warsztatu na farmie")
	for i in range(p.ITEMS.size()):
		for price in p.ITEMS[i][2]:
			p.buy(u,i)
		check(s.perks[i]==p.ITEMS[i][2].size(),"Nie udało się wykupić bonusu "+p.ITEMS[i][0])
	check(p.omega(s) and p.day(s)==s.day-3,"Kalendarz lub katalog Omega")
	s.ramp_angle=18
	u.go("flight")
	mods=u.sim.buffs
	check(mods.ramp==18 and mods.hud==1 and mods.redzone==0.7 and mods.thrust==1.15 and mods.gravity==0.9,"Parametry bonusów")
	u.go("archive",1)
	u.go("bonus",10)
	u.go("challenges")
	check(u.SaveSlots.valid(bytes_to_var(var_to_bytes(s))),"Nieprawidłowy format zapisu")
	u.queue_free()
	await process_frame
	if errors==0:print("PASS  •  35 wyzwań, 50 medali, 12 bonusów, archiwum, migracja i pojedynek")
	quit(1 if errors>0 else 0)
