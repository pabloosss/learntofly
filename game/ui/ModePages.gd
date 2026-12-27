extends "res://ui/Page.gd"

const Equipment = preload("res://progression/Equipment.gd")

func menu(u):
	u.modes.mode=""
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
	u.btn(page,"Leć w serii",Rect2(760,188,240,67),u.modes.choose.bind(u,"series"),35,"go")
	u.txt(page,"Przeleć 6 km bez przeciwników. Zaczynasz od deski i budujesz maszynę za zarobki z lotów. Osobna kasa i sprzęt.",Rect2(203,337,526,101),25)
	u.txt(page,"Rekord   %s m"%u.num(u.s.get("classic",{}).get("record",0)),Rect2(745,305,270,41),27,"body",u.TEAL,"center")
	u.btn(page,"Złóż maszynę",Rect2(760,354,240,67),u.modes.choose.bind(u,"classic"),36,"go")
	u.txt(page,"Wybierz budżet i bij rekord punktów. Liczy się tylko zakupiony zestaw.",Rect2(379,447,625,63),25)
	for i in 3:
		var score=u.s.get("arcade"+str(i),{}).get("score",0)
		u.btn(page,u.money(u.modes.BUDGETS[i]),Rect2(204+271*i,522,251,68),u.modes.choose.bind(u,"arcade",i),39,"buy")
		u.txt(page,"%s pkt"%u.num(score),Rect2(204+271*i,590,251,46),27,"body",u.TEAL,"center")

func builder(u):
	var state=u.modes.sheet(u.s)
	var page=u.paper(Rect2(87,38,1106,724),-0.8,"plain","clip")
	var classic=u.modes.mode=="classic"
	var free=state.budget-Equipment.total_cost(state)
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
		var next=Equipment.step_index(i, n, 1, u.progress.omega(u.s))
		u.workshop._dash(page,y,33,1073)
		u.txt(page,tabs[i],Rect2(36,y,154,70),31,"hand",u.BLUE)
		var cost=0 if setting else item.price
		if setting:
			var last=Equipment.max_level(i-4)
			cost = Equipment.cost_at_level(i-4, n)
			u.bar(page,Rect2(313,y+18,245,34),n,last)
			u.txt(page,"%d / %d"%[n,last],Rect2(612,y,120,70),27,"body",u.TEAL)
		else:
			u.gear_pic(page,item,Rect2(275,y+4,84,62))
			u.workshop._row(u,page,item.name,Rect2(370,y+2,395,37),29,"body",u.INK)
			u.workshop._row(u,page,item.info,Rect2(370,y+36,395,30),22,"body",u.TEAL)
		u.workshop._row(u,page,u.money(cost),Rect2(761,y,117,70),27,"body",u.INK,"right")
		if n>0:u.btn(page,"−",Rect2(193,y+8,68,56),u.modes.change_part.bind(u,i,-1),35,"tab")
		if next!=n:
			var diff=Equipment.next_price(state,i-4) if setting else u.kit[i][next].price-cost
			u.btn(page,"+  "+u.money(diff),Rect2(907,y+8,163,56),u.modes.change_part.bind(u,i,1),30,"buy" if free>=diff else "tab")
	u.workshop._dash(page,609,33,1073)
	u.btn(page,"Zdejmij części",Rect2(35,631,221,61),u.modes.reset_parts.bind(u),31,"box")
	u.txt(page,"Zmiana zwraca pełną cenę części.\nCel    6 000 m" if classic else "Pełny zwrot za wymieniane części.\nRekord    %s pkt"%u.num(state.score),Rect2(286,612,456,98),25,"body",u.TEAL,"center")
	u.workshop._fly(u,page,Rect2(766,621,301,88),"Start!",u.go.bind("flight"),55)
