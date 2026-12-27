extends RefCounted

const Enemies = preload("res://enemies/Enemies.gd")

# Seria korzysta ze sprzętu z kampanii. Klasyczny i Arcade mają własne
# zestawy. Każda zmiana zwraca cały koszt części, także na starcie z 0 $.
const BUDGETS = [1000,5000,25000]
const MULT = [2.6,2.2,1.75]
const Equipment = preload("res://progression/Equipment.gd")
const SIM = preload("res://flight/FlightSession.gd")
var mode = ""
var slot = 0

func _key():
	return "classic" if mode=="classic" else "arcade"+str(slot)

func sheet(s):
	var k=_key()
	if not s.has(k):
		s[k]={"act":1,"cleared":Enemies.FOES.size(),"record":0,"gear":[0,0,0,0],"levels":[0,0,0],
			"budget":0 if mode=="classic" else BUDGETS[slot],"score":0,"day":1,"won":false}
	return s[k]

func choose(u,name,budget=0):
	mode=name
	slot=budget
	if mode=="series":
		u.go("flight")
	else:
		u.go("build")

func change_part(u,i,change):
	var before = u.s.duplicate(true)
	var state=sheet(u.s)
	var list=state.gear if i<4 else state.levels
	var index=i if i<4 else i-4
	var old=list[index]
	list[index]=Equipment.step_index(i, old, change, u.progress.omega(u.s))
	var fee = Equipment.total_cost(state) - state.budget
	if fee > 0:
		list[index]=old
		u.note("Brakuje "+u.money(fee)+". Obniż poziom innej części albo wybierz tańszy model.")
	elif old!=list[index] and u._commit_change(before):
		u.go("build")

func reset_parts(u):
	var before = u.s.duplicate(true)
	var state=sheet(u.s)
	state.gear=[0,0,0,0]
	state.levels=[0,0,0]
	if u._commit_change(before):u.go("build")

func launch(u,mods):
	if mode=="series":
		var run=SIM.new(u.s,mods,{},false,true)
		run.f.record=u.s.get("series_distance",0)
		return run
	var state=sheet(u.s)
	var bonus=SIM.BASE.duplicate()
	if mode=="classic":u.progress.effects(u.s,bonus)
	var run=SIM.new(state,bonus)
	if mode=="arcade":run.f.goal=99999999
	run.f.challenge_mode=mode
	return run

func _score(r):
	var h=r.altitude
	var speed=r.speed
	var air=r.airborne
	var height=0.5*h+0.0021*h*h if h<=500 else 250.0*log(0.05*h-20.9)+420.0
	var time_points=0.95*air+0.02*air*air if air<=100 else 295.0+(air-100.0)
	var points=[r.distance*0.58,height,time_points,maxf(0.0,speed+0.002*speed*speed-21.0)]
	for i in 4:points[i]=ceili(points[i]*MULT[slot])
	return points

func settle(u,r):
	r.mode=mode
	var s=u.s
	if mode=="series":
		s.series_distance=maxi(s.get("series_distance",0),r.distance)
		s.combo_best=maxi(s.get("combo_best",0),r.combo)
		r.won=false
		r.message="Seria  %d / 7    •    Rekord  %d / 7    •    Cele w kampanii bez zmian."%[r.combo,s.combo_best]
		r.xp=0
		r.cash=0
		r.pays=[0,0,0,0]
		u._award(r)
		s.cash+=r.cash
		s.bp+=r.bp
		s.day+=1
		return
	var state=sheet(s)
	r.xp=0
	r.day=state.day
	state.record=maxi(state.record,r.distance)
	state.day+=1
	if mode=="classic":
		r.bp=50 if r.won and not state.won else 0
		if r.won:state.won=true
		state.budget+=r.cash
		r.message="Oaza! Całe 6 km bez przeszkód." if r.won else "Budżet na kolejny lot   "+u.money(state.budget)+"    •    Cel   6 000 m"
	else:
		r.pays=_score(r)
		var total=0
		for points in r.pays:total+=points
		r.cash=total
		r.new_record=total>state.score
		r.bp=maxi(0,floori(total/150.0)-floori(state.score/150.0))
		state.score=maxi(state.score,total)
		r.message="Budżet   %s    •    Rekord   %s pkt    •    +1 PB za każde 150 pkt rekordu"%[u.money(state.budget),u.num(state.score)]
	s.bp+=r.bp
