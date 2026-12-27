extends SceneTree

const Catalog = preload("res://progression/Catalog.gd")
const Enemies = preload("res://enemies/Enemies.gd")

# Osobne próby każdego elementu w Godocie. Każda próba zaczyna się
# na podstawowej rampie. Brak bonusów, celu oraz automatycznego celowania.
const Sim = preload("res://flight/FlightSession.gd")
const DT = 1.0/60
var flights = 0
var checks = 0
var failures = 0

func verify(ok, item, detail):
	checks += 1
	if not ok:
		failures += 1
		push_error("%s — %s" % [item.name,detail])

func takeoff(slot, index, kick_at=-1, engine=0):
	var gear = [0,0,engine,0]
	gear[slot] = index
	var sim = Sim.new({"act":1,"gear":gear,"levels":[0,0,0],"record":0,"cleared":0,"assist":false},Sim.BASE,{},true)
	for i in 150:
		sim.step(DT,0,false,false,i==kick_at)
		if sim.f.ramp>=1:break
	return sim

func drive(i, item):
	var cruise = takeoff(0,i)
	verify(item.type==("aktywny" if item.kick>0 else "pasywny"),item,"typ pojazdu")
	verify(("E daje" in item.info)==(item.kick>0),item,"opis wybicia")
	verify(is_equal_approx(cruise.f.vx*3.6,56.0+item.launch),item,"prędkość bez wybicia")
	for frame in [70,98,124]:
		var run = takeoff(0,i,frame)
		var gain = (run.f.vx-cruise.f.vx)*3.6
		verify(is_equal_approx(gain,item.kick if frame>=98 else 0.0),item,"premia za wybicie w kroku %d" % frame)

func wing(i, item):
	var test = takeoff(1,i)
	verify(item.type==("wirnik" if test.rotor else "szybowiec"),item,"typ skrzydła")
	verify(("limit %d km/h" % item.cap) in item.info,item,"opis progu oporu")
	verify(is_equal_approx(test.f.cap*3.6,item.cap),item,"próg oporu")
	var angle = 0.0
	for frame in 12:
		test.step(DT,1.0)
		verify(test.f.angle>angle,item,"reakcja na lewą strzałkę")
		angle = test.f.angle
	for frame in 6:test.step(DT)
	verify(is_equal_approx(test.f.angle,angle),item,"utrzymanie kąta")
	verify((test.f.rotor_fuel>0 and test.f.rotor_fuel<1) if item.type=="wirnik" else test.f.rotor_fuel==0,item,"własny zapas wirnika")
	# Porównaj ubytek prędkości tuż poniżej i powyżej granicy oporu.
	var loss = []
	for ratio in [0.95,1.15]:
		var probe = takeoff(1,i)
		var start = ratio*item.cap/3.6
		probe.f.vx = start
		probe.step(DT)
		loss.append(1-probe.f.vx/start)
	verify(loss[1]>loss[0],item,"opór ponad limitem")
	verify(is_equal_approx(test.length,7.8+1.24*item.glide),item,"czas bazowy")

func boost(i, item):
	var run = takeoff(2,i)
	var types = ["brak","dozowany","fajerwerki","impuls"]
	verify(item.mode>=0 and item.mode<types.size() and item.type==types[item.mode],item,"tryb napędu")
	verify(("Impuls" in item.info)==(item.mode==3),item,"opis impulsu")
	verify(("Odpal raz" in item.info)==(item.id=="powder" and item.mode==2),item,"opis zapłonu")
	verify((item.id=="powder")== (item.mode==2),item,"ciąg bez trzymania spacji")
	verify(("Dozuj" in item.info or "Trzymaj" in item.info)==(item.mode==1),item,"opis dozowania")
	for frame in 6:run.step(DT)
	verify(not run.f.boost and run.impulse==0,item,"samoczynny zapłon")
	run.step(DT,0,true,true)
	verify((run.impulse>0)==(item.mode!=0),item,"ciąg po pierwszym naciśnięciu")
	var expected = (item.thrust/3.6)*(1.0 if item.mode==3 else DT)
	verify(is_equal_approx(run.impulse,expected),item,"zmiana prędkości przed oporem")
	if item.mode!=0:
		var burn = (1.0 if item.mode==3 else DT)/item.capacity
		verify(is_equal_approx(run.f.fuel,1-burn),item,"zużycie paliwa lub impulsu")
	var left = run.f.fuel
	for frame in 18:run.step(DT)
	verify((run.impulse>0)==(item.mode==2),item,"ciąg po puszczeniu")
	verify((run.f.fuel<left)==(item.mode==2),item,"zużycie paliwa po puszczeniu")
	run.step(DT,0,true,true)
	verify((run.impulse>0)==(item.mode!=0),item,"ponowny zapłon")
	if item.mode==3:verify(run.f.charges==item.capacity-2,item,"liczba pozostałych impulsów")

func payload(i, item):
	var run = takeoff(3,i,-1,1)
	verify(item.type==("ładunek" if item.mass>1 else "gadżet"),item,"typ ładunku")
	verify(is_equal_approx(run.length,7.8*(1-item.loss/100.0)*(1.15 if item.id=="parasol" else 1.0)),item,"wpływ na szybowanie")
	verify(is_equal_approx(run.volume,run.engine.capacity*(1.35 if item.id=="can" else 1.0)),item,"pojemność zbiornika")
	run.f.speed = 100.0/3.6
	run.f.power = run.impact_power()
	verify(run.f.power==roundi(100*item.mass)+item.flat,item,"siła przy 100 km/h")
	if item.flat>0:
		run._hit(Enemies.FOES[0])
		run.f.speed = 100.0/3.6
		verify(run.spent and run.impact_power()==roundi(100*item.mass),item,"zużycie premii po trafieniu")
	if item.id=="spring":
		run._touch_down()
		verify(run.sprung and run.f.vy>0,item,"odbicie od ziemi")
		run.f.vy = -1
		run._touch_down()
		verify(run.sliding,item,"brak drugiego odbicia")

func full_flight(slot, i, item):
	var run = takeoff(slot,i,98)
	var used = 0
	var f = run.f
	verify(f.ids[slot]==item.id and f.ramp==1.0,item,"właściwy sprzęt na końcu rampy")
	# Aktywuj kolejny impuls co pół sekundy, ciąg dozowany trzymaj.
	for tick in 10801:
		var fire = tick==0 or (run.engine.mode==3 and tick%30==0)
		run.step(DT,0,run.engine.mode==1 or fire,fire)
		if run.impulse>0:used+=1
		if f.over:break
	var landed = f.over and f.y==0 and run.time_air<180.0
	verify(landed and f.x>0 and is_finite(f.x) and is_finite(f.speed),item,"przyziemienie przed limitem czasu")
	if run.engine.mode==3:verify(used==item.capacity and f.charges==0,item,"wykorzystanie wszystkich impulsów")
	if run.engine.mode==2:verify(used>1 and f.fuel<0.00001,item,"samoczynne spalanie do końca")
	if item.id=="spring":verify(run.sprung,item,"wykorzystanie sprężyny")
	if landed:flights+=1

func _initialize():
	var count = 0
	var ids = {}
	for slot in Catalog.KIT.size():
		for i in Catalog.KIT[slot].size():
			var item=Catalog.KIT[slot][i]
			count+=1
			verify(not item.id.is_empty() and not ids.has(item.id),item,"niepowtarzalny identyfikator")
			ids[item.id]=true
			full_flight(slot,i,item)
			match slot:
				0:drive(i,item)
				1:wing(i,item)
				2:boost(i,item)
				3:payload(i,item)
	print("Sprzęt • pozycje %d • ukończone loty %d • kontrole %d • błędy %d" % [count,flights,checks,failures])
	quit(1 if failures else 0)
