extends Control

## Zakładka Pilot: punkty rozwoju, medale, statystyki i wspólna baza obu aktów.
const UI = preload("res://ui/FarmUI.gd")
const Meta = preload("res://progression/Expeditions.gd")
const Progression = preload("res://progression/Progression.gd")
const Acts = preload("res://progression/Acts.gd")
const Loot = preload("res://progression/Loot.gd")
const Costumes = preload("res://render/Costumes.gd")
const MedalArt = preload("res://ui/MedalArt.gd")
const PAGES = ["player","medals","stats","base"]
var u
var chosen := 0
var coins := []
var side: Control

func setup(game, arg: int) -> void:
	u = game
	var tabs = [["Rozwój",u.go.bind("player"),u.meta.unspent_points(u)],["Medale",u.go.bind("medals")],["Statystyki",u.go.bind("stats")]]
	if u.s.oasis_done:tabs.append(["Baza",u.go.bind("base"),Acts.stars(u.s)])
	u.shell.subtabs(tabs,PAGES.find(u.page))
	var rows = [["sub","podzakładka"],["back","warsztat"],["fly","leć"]]
	match u.page:
		"player":
			_growth()
			rows = [["move","cecha"],["accept","dodaj punkt"]]+rows
		"medals":
			_medals(clampi(arg,0,49))
			rows = [["move","medal"]]+rows
		"stats":_stats()
		"base":
			_base()
			rows = [["updown","budynek"],["accept","ulepsz"]]+rows
	u.shell.hints(rows)

func _line(root, box: Rect2, title: String, value: String, even := false) -> void:
	var p = UI.panel(root,box,UI.SAND if even else Color("#f9e8c6"),10,0,0)
	UI.label(u,p,title,Rect2(16,0,box.size.x*.6,box.size.y),25,UI.INK,"body","left")
	UI.label(u,p,value,Rect2(box.size.x*.55,0,box.size.x*.45-16,box.size.y),28,UI.TEAL,"marker","right")

func _percent(value: float) -> String:
	return ("+%s%%"%String.num(snappedf(100.*value,.1),1).trim_suffix(".0")).replace(".",",")

func _growth() -> void:
	var card = UI.panel(self,Rect2(28,182,360,652),UI.deep(u),18,5,5)
	for ring in 9:
		card.draw.connect(func():card.draw_circle(Vector2(180,250),170.-ring*15,Color("#ffd99611"),true,-1,true))
	Costumes.preview(u,card,Rect2(26,30,308,420),u.s.closet.wear)
	UI.label(u,card,"Poziom %d"%u.level(),Rect2(14,456,332,64),50,UI.HONEY,"marker")
	var top = 75*u.level()*u.level()
	var low = 75*(u.level()-1)*(u.level()-1)
	UI.meter(card,Rect2(30,526,300,26),float(u.s.xp-low)/(top-low),UI.BUY)
	UI.label(u,card,"Do awansu:  %s EXP"%u.num(top-u.s.xp),Rect2(14,558,332,36),24,UI.PAPER)
	UI.label(u,card,Loot.info(u.s.closet.wear).name,Rect2(14,596,332,36),23,UI.HONEY)
	var p = UI.panel(self,Rect2(412,182,1161,556),UI.PAPER,18,5,5)
	var left = u.meta.unspent_points(u)
	UI.label(u,p,"Wolne punkty:  %d"%left if left else "Brak wolnych punktów",Rect2(24,12,560,54),36,UI.INK,"marker","left")
	UI.label(u,p,"Każdy awans daje jeden punkt",Rect2(660,14,476,50),24,UI.GREY,"body","right")
	var sums = u.meta.effects(u)
	if u.s.act==2:
		sums.merge({"drag":1.0,"thrust":1.0})
		u.research.effects(u.s,sums)
	for col in [["Punkty",330,100],["Z punktów",440,150],["Razem w locie",600,220]]:UI.label(u,p,col[0],Rect2(col[1],70,col[2],32),21,UI.GREY)
	for i in Meta.STATS.size():
		var row = UI.panel(p,Rect2(18,106+i*72,1125,64),UI.SAND if i%2==0 else Color("#f9e8c6"),12,0,0)
		var n = u.s.stats[i]
		UI.label(u,row,Meta.NAMES[i],Rect2(18,0,290,64),29,UI.INK,"body","left")
		UI.label(u,row,str(n),Rect2(312,0,100,64),32,UI.INK,"marker")
		UI.label(u,row,_percent(u.meta.stat_bonus(n)),Rect2(422,0,150,64),26,UI.GREY)
		UI.label(u,row,_percent(sums[Meta.STATS[i]]-1.),Rect2(582,0,220,64),29,UI.TEAL,"marker")
		if left<1:continue
		var one = UI.button(u,row,Rect2(840,7,122,50),u.meta.allocate.bind(u,i,1),"+1",29,UI.BUY)
		one.name = "Plus%d"%i
		if i==0:one.set_meta("nav_start",true)
		if left>=5:UI.button(u,row,Rect2(980,7,122,50),u.meta.allocate.bind(u,i,5),"+5",29,UI.BUY).name = "Five%d"%i
	UI.text_block(u,p,"„Razem” obejmuje punkty, relikty, bazę i części. Punkty możesz w każdej chwili rozdać od nowa za darmo.",Rect2(24,476,760,62),22,UI.GREY,"left")
	if u.s.stats.any(func(n):return n>0):UI.button(u,p,Rect2(820,474,320,62),u.meta.refund.bind(u),"Rozdaj od nowa",28).name = "Refund"

func _medals(index: int) -> void:
	chosen = index
	var p = UI.panel(self,Rect2(28,182,1130,652),UI.PAPER,18,5,5)
	for i in 50:
		var b = UI.button(u,p,Rect2(15+110*(i%10),14+126*floori(i/10.),104,118),_press.bind(i),"",20,UI.SAND)
		b.name = "Medal%d"%i
		b.accessibility_name = Progression.MEDALS[i][0]
		b.set_meta("pick",_pick.bind(i))
		b.mouse_entered.connect(_pick.bind(i))
		if i==index:b.set_meta("nav_start",true)
		MedalArt.coin(u,b,i,Vector2(52,60),1.28)
		coins.append(b)
	side = Control.new()
	side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(side)
	_medal_card()

func _pick(i: int) -> void:
	if chosen==i:return
	chosen = i
	_medal_card()

func _press(i: int) -> void:
	chosen = i
	var before = u.s.duplicate(true) if i==49 else {}
	if u.progress.unlock_secret(u.s,i):
		Loot.reward(u.s,"silver")
		if not u._commit_change(before):return
		u.go("medals",49)
		u.sound("buy")
		return
	_medal_card()

func _medal_card() -> void:
	for k in coins.size():UI.select(coins[k],false,Color("#ffe58b") if k==chosen else Color("#c9f3dd") if k in u.s.badges else UI.SAND)
	for child in side.get_children():
		side.remove_child(child)
		child.queue_free()
	var m = Progression.MEDALS[chosen]
	var done = chosen in u.s.badges
	var p = UI.panel(side,Rect2(1184,182,389,556),UI.PAPER,18,5,5)
	UI.label(u,p,"Zdobyte medale:  %d / 50"%u.s.badges.size(),Rect2(14,12,361,40),25,UI.TEAL)
	MedalArt.coin(u,p,chosen,Vector2(194,160),2.7)
	UI.label(u,p,m[0],Rect2(12,248,365,56),38,UI.INK,"marker")
	UI.text_block(u,p,"Wystarczyło kliknąć ten medal!" if chosen==49 and done else m[4],Rect2(24,308,341,94),24,UI.INK,"center")
	if done:
		UI.tick(p,Vector2(96,430),28)
		UI.label(u,p,"Zdobyty",Rect2(136,414,190,58),33,UI.TEAL,"marker","left")
	else:
		var value = u.progress.earned_points(u.s) if m[1]=="points" else u.s.journey.get(m[1],0)
		UI.meter(p,Rect2(34,414,321,26),float(value)/m[2])
		UI.label(u,p,"%s / %s"%[u.num(floorf(value)),u.num(m[2])],Rect2(24,444,341,36),25,UI.TEAL)
	UI.label(u,p,"%d PB i srebrna skrzynka"%m[3],Rect2(14,490,361,46),25,UI.GREY if done else UI.INK)

func _stats() -> void:
	var s = u.s
	var act = str(int(s.act))
	var record = s.closet.records.get(act,{})
	var week = s.closet.records.get("week"+act,{})
	if int(week.get("week",-1))!=Loot.week():week = {}
	var p = UI.panel(self,Rect2(28,182,744,652),UI.PAPER,18,5,5)
	UI.label(u,p,"Rekordy   •   Akt %s"%("II" if s.act==2 else "I"),Rect2(24,12,696,54),38,UI.INK,"marker","left")
	var best = [["Dystans",u.num(s.best[0])+" m"],["Wysokość",u.num(s.best[1])+" m"],["Prędkość",u.num(s.best[3])+" km/h"],["Najdalej w tym tygodniu",u.num(week.get("distance",0))+" m"],["Lot nr",u.num(s.day)]]
	for i in best.size():_line(p,Rect2(18,76+i*66,708,58),best[i][0],best[i][1],i%2==0)
	UI.label(u,p,"Zestaw z najdalszego lotu",Rect2(24,414,696,46),29,UI.TEAL,"marker","left")
	var gear = record.get("gear",[])
	if gear.is_empty():UI.label(u,p,"Pojawi się po pierwszym locie w kampanii",Rect2(24,466,696,52),25,UI.GREY,"body","left")
	for i in mini(4,gear.size()):
		var box = UI.panel(p,Rect2(18+(i%2)*358,466+floori(i/2.)*82,350,72),UI.SAND,12,0,0)
		UI.label(u,box,str(gear[i]),Rect2(12,0,326,72),25,UI.INK)
	var j = s.journey
	var all = UI.panel(self,Rect2(796,182,777,556),UI.PAPER,18,5,5)
	UI.label(u,all,"Cała kariera",Rect2(24,12,729,54),38,UI.INK,"marker","left")
	var rows = [["Pokonany dystans",u.num(j.metres)+" m"],["Loty w kampanii",u.num(j.days)],["Rozbite cele",u.num(j.kills)],["Pełne obroty",u.num(j.get("turns",0))],["Medale","%d / 50"%s.badges.size()],["Wyzwania","%d / 35"%s.trials.size()],["Otwarte skrzynki",u.num(s.opened)]]
	for i in rows.size():_line(all,Rect2(18,76+i*66,741,58),rows[i][0],rows[i][1],i%2==0)

func _base() -> void:
	var s = u.s
	var left = Acts.stars(s)
	var p = UI.panel(self,Rect2(28,182,1130,652),UI.PAPER,18,5,5)
	UI.label(u,p,"Baza wypraw",Rect2(24,10,460,56),40,UI.INK,"marker","left")
	u.pic(p,"star",Rect2(1052,12,52,52))
	UI.label(u,p,"Wolne gwiazdki:  %d"%left,Rect2(620,10,420,56),32,UI.TEAL,"marker","right")
	for i in Acts.BASE.size():
		var row = Acts.BASE[i]
		var level = s.base_levels[i]
		var amount = roundi(row[3]*100)
		var box = UI.panel(p,Rect2(18,76+i*94,1094,86),UI.SAND if i%2==0 else Color("#f9e8c6"),12,0,0)
		u.pic(box,row[4],Rect2(16,8,78,70))
		UI.label(u,box,row[0],Rect2(112,4,250,44),30,UI.INK,"body","left")
		UI.label(u,box,"%s  +%d%%"%[row[1],level*amount],Rect2(112,43,290,36),24,UI.TEAL,"body","left")
		for k in 3:UI.meter(box,Rect2(424+k*112,31,100,24),1. if k<level else 0.)
		if level>=3:
			UI.tick(box,Vector2(850,30),24)
			UI.label(u,box,"Maksimum",Rect2(886,10,180,64),27,UI.TEAL,"body","left")
		elif left>0:
			var b = UI.button(u,box,Rect2(806,11,272,62),Acts.expand.bind(u,i),"Ulepsz  +%d%%"%amount,28,UI.BUY)
			b.name = "Base%d"%i
			b.accessibility_name = "Ulepsz "+row[0]
		else:UI.label(u,box,"Następny  +%d%%"%amount,Rect2(806,11,272,62),25,UI.GREY)
	var note = UI.panel(self,Rect2(1184,182,389,556),UI.PAPER,18,5,5)
	UI.label(u,note,"Skąd gwiazdki?",Rect2(14,10,361,52),36,UI.INK,"marker")
	var kills = s.kills.slice(0,3).filter(func(n):return n>0).size()
	var dist = "Wszystkie zdobyte"
	for goal in Acts.DISTANCES:
		if s.polar<goal:
			dist = "%s / %s m"%[u.num(s.polar),u.num(goal)]
			break
	var modules = "Wszystkie zdobyte"
	for goal in Acts.MODULES:
		if s.lab.fitted.size()<goal:
			modules = "%d / %d"%[s.lab.fitted.size(),goal]
			break
	var ways = [["Dotarcie do oazy","Zdobyta"],["Rekord w Akcie II",dist],["Kupione moduły",modules],["Trzy różne morsy","%d / 3"%kills]]
	for i in 4:
		UI.label(u,note,ways[i][0],Rect2(22,68+i*70,345,34),24,UI.INK,"body","left")
		UI.label(u,note,ways[i][1],Rect2(22,98+i*70,345,32),23,UI.TEAL,"body","left")
	var fame = UI.panel(note,Rect2(16,362,357,178),UI.SAND,13,0,0)
	UI.label(u,fame,"Prestiż  %d / 3"%Acts.prestige(s),Rect2(10,8,337,46),32,UI.INK,"marker")
	UI.text_block(u,fame,"Po 24, 30 i 36 km dostajesz po 5% większe zarobki. Premie z bazy działają w obu aktach.",Rect2(16,56,325,86),21,UI.TEAL,"center")
	if s.get("old_polar",0)>0:UI.label(u,fame,"Dawny rekord:  %s m"%u.num(s.old_polar),Rect2(10,142,337,30),19,UI.GREY)
