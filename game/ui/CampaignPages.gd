extends "res://ui/Page.gd"

const Acts = preload("res://progression/Acts.gd")
const World = preload("res://world/World.gd")

func _line(u,p,value,box,size,ink=INK,font="body",align="center"):
	return u.profile._row(u,p,value,box,size,font,ink,align)

func acts(u) -> void:
	var s: Dictionary = u.s
	if not s.oasis_done:
		u.go("work")
		return
	var title=u.paper(Rect2(237,29,806,92),-.6,"grid","tape")
	_line(u,title,"Dziennik podróży",Rect2(18,3,771,85),62,BLUE,"hand")
	u.btn(u,"Kurnik" if u.sub_from_hub else "Warsztat",Rect2(1056,38,195,66),u.leave_sheet,37,"back")
	for i in 2:
		var active = s.act==i+1
		var data = s if active else s.other_camp
		var card=u.paper(Rect2(74+i*586,147,541,465),-2.0 if i==0 else 2.0,"photo","pin")
		u.pic(card,"oasis" if i==0 else "polar",Rect2(18,18,505,217))
		var ribbon = u.btn(card,"Akt I   •   6 km" if i==0 else "Akt II   •   24 km",Rect2(16,190,224,53),u.switch_act.bind(i+1),32,"active" if active else "tab")
		ribbon.rotation_degrees=-3.0
		_line(u,card,"Ciepłe kraje" if i==0 else "Antarktyda",Rect2(12,245,518,60),52,BLUE,"hand")
		var stats="Dzień %d    •    %s    •    Rekord %s m" % [u.progress.day(data) if active else maxi(1,data.day-s.perks[0]),u.money(data.cash),u.num(s.record if i==0 else s.polar)]
		if i==1 and not active and data.day==1 and not s.polar:
			stats="Nowa przystań  •  Start od zera  •  Osobne zakupy"
		_line(u,card,stats,Rect2(21,302,499,53),28,INK)
		var action="Wróć do warsztatu" if active else ("Wróć na farmę" if i==0 else "Zacznij Akt II" if data.day==1 and not s.polar else "Wróć do przystani")
		u.btn(card,action,Rect2(82,366,377,75),u.switch_act.bind(i+1),43,"box" if active else "go")
	var slip=u.paper(Rect2(88,649,1104,122),-.6,"yellow","tape")
	u.pic(slip,"star",Rect2(30,25,70,69))
	_line(u,slip,"Wspólna baza    •    Wolne gwiazdki  %d"%Acts.stars(s),Rect2(117,9,605,55),38,TEAL,"hand","left")
	_line(u,slip,"Zachowujesz poziom, medale, relikty, skórki i stałe premie.",Rect2(117,59,612,49),25,INK,"body","left")
	u.btn(slip,"Rozbuduj bazę",Rect2(765,24,301,74),u.go.bind("base"),40,"go")

func base(u) -> void:
	var s: Dictionary = u.s
	if not s.oasis_done:
		u.go("work")
		return
	var p=u.paper(Rect2(42,49,766,700),-1.0,"grid","tape")
	_line(u,p,"Baza wypraw",Rect2(35,21,386,77),59,BLUE,"hand","left")
	u.pic(p,"star",Rect2(475,36,49,47))
	var left = Acts.stars(s)
	_line(u,p,"Wolne gwiazdki  %d"%left,Rect2(534,22,207,75),29,TEAL)
	_line(u,p,"Koszt poziomu to 1 gwiazdka. Każdy budynek ma 3 poziomy.",Rect2(29,102,703,45),25)
	for i in Acts.BASE.size():
		var entry = Acts.BASE[i]
		var rank = s.base_levels[i]
		var y = 161 + 85*i
		u.profile._divider(p,y,24,737)
		u.pic(p,entry[4],Rect2(28,y+11,65,57))
		_line(u,p,entry[0],Rect2(104,y+3,199,43),32,BLUE,"hand","left")
		var amount = roundi(entry[3]*100)
		_line(u,p,entry[1]+"  +%d%%"%(rank*amount),Rect2(104,y+42,235,37),23,TEAL,"body","left")
		u.bar(p,Rect2(356,y+26,136,35),rank,3)
		if rank<3 and left>0:
			u.btn(p,"Ulepsz  +%d%%"%amount,Rect2(521,y+13,209,59),Acts.expand.bind(u,i),30,"buy")
		else:
			_line(u,p,"Maksimum" if rank==3 else "Następny  +%d%%"%amount,Rect2(516,y+11,214,61),26,TEAL if rank==3 else GREY)
	var note=u.paper(Rect2(849,79,389,399),2.2,"plain","pin")
	_line(u,note,"Jak zdobyć gwiazdki?",Rect2(18,27,350,68),39,BLUE,"hand")
	var goals=["Oaza w Akcie I    +1","Dystans w Akcie II","Zakupione moduły","Pierwsze wygrane z morsami"]
	var kills=0
	for k in 3:
		if s.kills[k]>0:kills+=1
	var dist = "Wszystkie progi zdobyte"
	for goal in Acts.DISTANCES:
		if s.polar<goal:
			dist="Rekord  %s / %s m"%[u.num(s.polar),u.num(goal)]
			break
	var modules = "Wszystkie progi zdobyte"
	for goal in Acts.MODULES:
		if s.lab.fitted.size()<goal:
			modules="Postęp  %d / %d"%[s.lab.fitted.size(),goal]
			break
	var lines=["Zdobyta",dist,modules,"%d / 3  •  Po jednej za każdego"%kills]
	for i in 4:
		var y=101+i*69
		_line(u,note,goals[i],Rect2(29,y,335,33),25,INK,"body","left")
		_line(u,note,lines[i],Rect2(29,y+31,335,31),23,TEAL,"body","left")
	var prestige=u.paper(Rect2(843,505,397,234),-1.5,"yellow","tape")
	_line(u,prestige,"Prestiż  %d / 3"%Acts.prestige(s),Rect2(22,18,353,56),43,BLUE,"hand")
	_line(u,prestige,"24, 30 i 36 km  •  +5% zarobków za próg",Rect2(22,79,353,40),24)
	_line(u,prestige,"Po finale lecisz dalej po rekordy.",Rect2(21,123,353,42),24,TEAL)
	if s.get("old_polar",0)>0:
		_line(u,prestige,"Dawny rekord z mnożnikiem  %s m"%u.num(s.old_polar),Rect2(24,166,348,41),21,GREY)
	u.btn(u,"Oba akty",Rect2(1040,24,184,58),u.go.bind("acts"),36,"back")
