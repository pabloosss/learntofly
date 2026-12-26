extends RefCounted

# Seria korzysta ze sprzętu z kampanii. Klasyczny i Arcade mają własne
# zestawy. Każda zmiana zwraca cały koszt części, także na starcie z 0 $.
const BUDGETS = [1000,5000,25000]
const MULT = [2.6,2.2,1.75]
const DATA = preload("res://Data.gd")
const SIM = preload("res://Sim.gd")
var mode = ""
var slot = 0

func _key():
	return "classic" if mode=="classic" else "arcade"+str(slot)

func _sheet(s):
	var k=_key()
	if not s.has(k):
		s[k]={"act":1,"cleared":7,"record":0,"gear":[0,0,0,0],"levels":[0,0,0],
			"budget":0 if mode=="classic" else BUDGETS[slot],"score":0,"day":1,"won":false}
	return s[k]

func _cost(u,state):
	var total=0
	for i in 4:
		total+=u.kit[i][state.gear[i]].price
	for i in 3:
		for j in state.levels[i]:
			total+=DATA.COSTS[i][j]
	return total

func _choose(u,name,budget=0):
	mode=name
	slot=budget
	if mode=="series":
		u.go("flight")
	else:
		u.go("build")

func _step(u,i,change):
	var state=_sheet(u.s)
	var list=state.gear if i<4 else state.levels
	var index=i if i<4 else i-4
	var last=u.kit[i].size()-(1 if u.progress.omega(u.s) else 2) if i<4 else 10
	var old=list[index]
	list[index]=clampi(old+change,0,last)
	if _cost(u,state)>state.budget:
		var fee=_cost(u,state)-state.budget
		list[index]=old
		u.note("Brakuje "+u.money(fee)+". Obniż poziom innej części albo wybierz tańszy model.")
	elif old!=list[index]:
		u.save_game()
		u.go("build")

func _reset(u):
	var state=_sheet(u.s)
	state.gear=[0,0,0,0]
	state.levels=[0,0,0]
	u.save_game()
	u.go("build")

func launch(u,mods):
	if mode=="series":
		var run=SIM.new(u.s,mods,{},false,true)
		run.f.record=u.s.get("series_distance",0)
		return run
	var state=_sheet(u.s)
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
	var state=_sheet(s)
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

func menu(u):
	mode=""
	var page=u.paper(Rect2(113,64,1054,676),-1.6,"plain","tape")
	u.txt(page,"Tryby lotu",Rect2(44,14,643,97),67,"hand",u.BLUE)
	u.btn(page,"Wróć",Rect2(876,24,195,66),u.go.bind("work"),38,"back")
	for i in 3:
		var y=125+i*165
		u.pic(page,["tank","kite","rocket"][i],Rect2(39,y+11,133,117))
		u.txt(page,["Seria","Klasyczny","Arcade"][i],Rect2(202,y-4,350,55),43,"hand",u.BLUE)
		u.workshop._dash(page,y-10,32,1015)
	var copy="Rozbij jak najwięcej celów za jednym razem. Leć swoim sprzętem. Wypłata tylko za nowe medale i wyzwania."
	u.txt(page,copy,Rect2(203,175,526,92),25)
	u.txt(page,"Rekord   %d / 7"%u.s.get("combo_best",0),Rect2(757,140,246,41),28,"body",u.TEAL,"center")
	u.btn(page,"Leć w serii",Rect2(760,188,240,67),_choose.bind(u,"series"),35,"go")
	u.txt(page,"Przeleć 6 km bez przeciwników. Zaczynasz od deski i budujesz maszynę za zarobki z lotów. Osobna kasa i sprzęt.",Rect2(203,337,526,101),25)
	u.txt(page,"Rekord   %s m"%u.num(u.s.get("classic",{}).get("record",0)),Rect2(745,305,270,41),27,"body",u.TEAL,"center")
	u.btn(page,"Złóż maszynę",Rect2(760,354,240,67),_choose.bind(u,"classic"),36,"go")
	u.txt(page,"Wybierz budżet i bij rekord punktów. Liczy się tylko zakupiony zestaw.",Rect2(379,447,625,63),25)
	for i in 3:
		var score=u.s.get("arcade"+str(i),{}).get("score",0)
		u.btn(page,u.money(BUDGETS[i]),Rect2(204+271*i,522,251,68),_choose.bind(u,"arcade",i),39,"buy")
		u.txt(page,"%s pkt"%u.num(score),Rect2(204+271*i,590,251,46),27,"body",u.TEAL,"center")

func builder(u):
	var state=_sheet(u.s)
	var page=u.paper(Rect2(87,38,1106,724),-0.8,"plain","clip")
	var classic=mode=="classic"
	var free=state.budget-_cost(u,state)
	var title="Klasyczny    •    Dzień %d"%state.day if classic else "Arcade    •    "+u.money(state.budget)
	u.txt(page,title,Rect2(35,18,552,80),53,"hand",u.BLUE)
	u.txt(page,"Wolne   "+u.money(free),Rect2(568,21,316,68),35,"body",u.TEAL,"right")
	u.btn(page,"Tryby",Rect2(927,20,190,66),u.go.bind("modes"),38,"back")
	var tabs=["Pojazd","Skrzydła","Dopalacz","Gadżet","Rozbieg","Rampa","Bak"]
	for i in 7:
		var y=105+i*72
		var setting=i>=4
		var n=state.levels[i-4] if setting else state.gear[i]
		var item={} if setting else u.kit[i][n]
		var last=10 if setting else u.kit[i].size()-(1 if u.progress.omega(u.s) else 2)
		u.workshop._dash(page,y,33,1073)
		u.txt(page,tabs[i],Rect2(36,y,154,70),31,"hand",u.BLUE)
		var cost=0 if setting else item.price
		if setting:
			for j in n:cost+=DATA.COSTS[i-4][j]
			u.bar(page,Rect2(313,y+18,245,34),n,10)
			u.txt(page,"%d / 10"%n,Rect2(612,y,120,70),27,"body",u.TEAL)
		else:
			u.gear_pic(page,item,Rect2(275,y+4,84,62))
			u.workshop._row(u,page,item.name,Rect2(370,y+2,395,37),29,"body",u.INK)
			u.workshop._row(u,page,item.info,Rect2(370,y+36,395,30),22,"body",u.TEAL)
		u.workshop._row(u,page,u.money(cost),Rect2(761,y,117,70),27,"body",u.INK,"right")
		if n>0:u.btn(page,"−",Rect2(193,y+8,68,56),_step.bind(u,i,-1),35,"tab")
		if n<last:
			var diff=DATA.COSTS[i-4][n] if setting else u.kit[i][n+1].price-cost
			u.btn(page,"+  "+u.money(diff),Rect2(907,y+8,163,56),_step.bind(u,i,1),30,"buy" if free>=diff else "tab")
	u.workshop._dash(page,609,33,1073)
	u.btn(page,"Zdejmij części",Rect2(35,631,221,61),_reset.bind(u),31,"box")
	u.txt(page,"Zmiana zwraca pełną cenę części.\nCel    6 000 m" if classic else "Pełny zwrot za wymieniane części.\nRekord    %s pkt"%u.num(state.score),Rect2(286,612,456,98),25,"body",u.TEAL,"center")
	u.workshop._fly(u,page,Rect2(766,621,301,88),"Start!",u.go.bind("flight"),55)
