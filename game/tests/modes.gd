extends SceneTree

# Przejścia między trybami działają na jednym zapisie w pamięci.
class Pilot extends "res://Main.gd":
	func _ready():
		saving=false
		s=initial()
		meta.setup(self)
		progress.setup(s)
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

func fly(rate=60):
	if u.page!="flight":u.go("flight")
	for i in 180 * rate:
		u.sim.step(1.0/rate,0,true)
		if u.sim.f.over:
			u._land()
			check(u.SaveSlots.valid(bytes_to_var(var_to_bytes(u.s))),"Nieprawidłowy zapis trybu "+u.modes.mode)
			return
	check(false,"Nieskończony lot")

func run():
	u=Pilot.new()
	root.add_child(u)
	await process_frame
	var s=u.s
	u.go("modes")
	u.modes.choose(u,"arcade",1)
	u.modes.change_part(u,0,1)
	check(s.arcade1.gear[0]==1 and u.Equipment.total_cost(s.arcade1)==35,"Koszt w Arcade")
	u.modes.change_part(u,0,-1)
	check(u.Equipment.total_cost(s.arcade1)==0,"Niepełny zwrot za części")
	u.modes.change_part(u,0,11)
	check(s.arcade1.gear[0]==0,"Zakup powyżej budżetu")
	fly()
	var score=u.result.cash
	check(score>150 and s.arcade1.score==score and s.bp==floori(score/150.),"Pierwszy rekord")
	u.after_results()
	check(u.page=="build","Powrót do budowy w Arcade")
	fly()
	check(u.result.bp==0 and s.cash==0 and s.day==1 and s.arcade1.budget==5000,"Powtórne rozliczenie rekordu Arcade")
	u.go("modes")
	u.modes.choose(u,"classic")
	fly()
	check(s.classic.budget==61 and s.classic.day==2 and s.classic.record==110,"Start trybu klasycznego")
	u.after_results()
	u.modes.change_part(u,0,1)
	check(s.classic.gear[0]==1 and s.gear[0]==0 and s.cash==0 and s.day==1,"Rozdzielenie warsztatów")
	u.go("work")
	s.gear=[0,2,1,0]
	# Kontakt z obrysem w v35 następuje ok. 3,09 m przed środkiem celu.
	# Dwa punkty odniesienia odtwarzają krok historyczny i bieżący z innymi
	# poziomami rampy, tak aby obie próby zaczynały się słabym trafieniem.
	for sample in [[60, [1,2,0], 74], [144, [2,0,0], 62]]:
		s.cleared = 0
		s.levels = sample[1]
		fly(sample[0])
		check(absf(u.result.raw-396.907)<0.002, "Kontakt z obrysem pierwszego celu")
		check(u.result.impact==sample[2] and s.damage==sample[2] and s.cleared==0 and u.target().power==80-sample[2],"Pierwsza strata wytrzymałości celu")
		u.after_results()
		fly(sample[0])
		check(s.cleared==1 and s.damage==0 and u.target().power==120,"Dobijanie bez przenoszenia obrażeń na drugi cel")
		u.after_results()
	s.gear=[11,17,16,11]
	s.levels=[10,10,10]
	s.damage=10
	u.go("modes")
	u.modes.choose(u,"series")
	fly()
	check(s.combo_best==7 and s.cleared==1 and s.damage==10 and s.act==1,"Cała seria bez modyfikacji celów kampanii")
	check(u.result.cash==u.result.challenge_cash and u.result.xp==0,"Nagrody w serii")
	u.after_results()
	check(u.page=="modes" and u.modes.mode=="","Powrót z serii")
	var broken=s.duplicate(true)
	broken.arcade1.gear[1]=-1
	check(not u.SaveSlots.valid(broken),"Uszkodzony profil Arcade")
	u.queue_free()
	await process_frame
	if errors==0:print("PASS  •  Arcade, klasyczny, obrażenia, seria 7/7 i niezależne zapisy")
	quit(1 if errors else 0)
