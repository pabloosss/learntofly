extends "res://ui/TripPage.gd"

const RouteMap = preload("res://ui/RouteMap.gd")
const Route = preload("res://ui/Route.gd")
const Enemies = preload("res://enemies/Enemies.gd")
const World = preload("res://world/World.gd")
const Trials = preload("res://ui/Tasks.gd")
var _target: Control
var _shown := -1

func setup(game, _arg: int) -> void:
	top(game,0)
	if u.s.oasis_done:
		for i in 2:
			var on = u.s.act==i+1
			var b = UI.button(u,self,Rect2(1096+242*i,104,228,54),func():
				if u.s.act!=i+1:u.switch_act(i+1)
			,["Akt I  ·  Farma","Akt II  ·  Biegun"][i],27,UI.HONEY if on else UI.PAPER)
			b.name = "Act%d"%(i+1)
			if u.s.act==2 and on:b.set_meta("nav_start",true)
	var map = RouteMap.new()
	map.position = Vector2(35,180)
	add_child(map)
	map.setup(u,u.record(),"Rekord  %s m"%u.num(u.record()),_goal_card if u.s.act==2 else _show)
	if u.s.act==2:
		_goal_card()
		_hunts()
	else:
		_show(mini(u.s.cleared,u.foes.size()))
		_trials()
	_records()
	u.shell.hints([["move","cel"],["accept","wybierz"],["sub","widok"],["back","warsztat"],["fly","leć"]])

func _card(box: Rect2) -> Panel:
	return UI.panel(self,box,UI.PAPER,18,5,5)

# Karta celu w Akcie I. Po minięciu ostatniego przeciwnika pokazuje oazę.
func _show(i: int) -> void:
	if _shown==i:return
	_shown = i
	if is_instance_valid(_target):_target.queue_free()
	var p = _card(Rect2(28,478,560,360))
	_target = p
	if i>=u.foes.size():
		u.pic(p,"oasis",Rect2(18,20,212,190))
		heading(p,"Oaza",Vector2(250,18),290)
		pair(p,Rect2(250,72,288,44),"Dystans",u.num(World.OASIS)+" m")
		pair(p,Rect2(250,118,288,44),"Rekord",u.num(u.s.record)+" m")
		UI.text_block(u,p,"Oaza zdobyta! Leć dalej po rekord albo ruszaj na biegun." if u.s.oasis_done else "Trasa wolna. Doleć do oazy, a bociany przestaną się śmiać.",Rect2(24,236,512,100),26,UI.INK,"left")
		return
	var foe = u.foes[i]
	var known = Route.known(u.s,i)
	var face = u.pic(p,"foe%d"%i,Rect2(20,18,206,214))
	if not known:face.modulate = Color("#4c3b45")
	heading(p,foe.name if known else "Nieznany cel",Vector2(248,16),296)
	pair(p,Rect2(250,70,288,44),"Dystans",u.num(foe.x)+" m")
	if known:
		pair(p,Rect2(250,116,288,44),"Wysokość",u.num(foe.h)+" m")
		pair(p,Rect2(250,162,288,44),"Siła uderzenia",u.num(foe.power))
	var tip = "Obniż lot przed celem. Z rozpędu uderzysz mocniej."
	if i<u.s.cleared:tip = "Pokonany. Możesz trafić go jeszcze raz w trybie Seria."
	elif not known:
		var reveal = maxi(0,foe.x-Enemies.radar_distance(foe))
		tip = "Poznasz go po przeleceniu %s m."%u.num(reveal)
	elif i==u.s.cleared and u.s.damage>0:tip = "Poprzedni cios zostawił ślad. Uderz jeszcze raz!"
	UI.text_block(u,p,tip,Rect2(24,250,512,92),26,UI.INK,"left")

func _trials() -> void:
	var p = _card(Rect2(606,478,560,360))
	heading(p,"Zadania na ten lot",Vector2(22,12))
	var list = Trials.nearest(u,3)
	if list.is_empty():
		UI.text_block(u,p,"Wszystkie wyzwania zaliczone. Zostały już tylko rekordy!",Rect2(24,80,510,110),28,UI.TEAL,"left")
	for k in list.size():
		var t = list[k]
		var y = 68+k*82
		UI.label(u,p,t.title,Rect2(20,y,330,36),26,UI.INK,"body","left")
		UI.label(u,p,"%s / %s"%[u.num(t.value),u.num(t.goal)],Rect2(350,y,186,36),24,UI.TEAL,"body","right")
		UI.meter(p,Rect2(22,y+38,514,20),float(t.value)/t.goal)
	var b = UI.button(u,p,Rect2(386,10,154,46),u.go.bind("tasks"),"Wszystkie",24,UI.LIGHT)
	b.name = "AllTasks"

func _records() -> void:
	var p = _card(Rect2(1184,478,391,262))
	heading(p,"Twoje rekordy",Vector2(22,8),340)
	var best = u.s.best
	var rows = [["Dystans",u.num(u.record())+" m"],["Wysokość",u.num(best[1])+" m"],["Czas lotu",("%.1f s"%best[2]).replace(".",",")],["Prędkość",u.num(best[3])+" km/h"]]
	for i in 4:pair(p,Rect2(22,58+47*i,344,44),rows[i][0],rows[i][1],25)

# Bez wyboru pokazuje najbliższy cel, po kliknięciu portretu wybranego przeciwnika.
func _goal_card(i: int = -1) -> void:
	if is_instance_valid(_target):_target.queue_free()
	var goal = Route.goal(u)
	var beaten = Route.EnemyRoster.beaten(u.s)
	if i>=0:
		var rival = Enemies.POLAR[i]
		var seen = Route.known(u.s,i)
		goal = {"name":rival.name if seen else "Nieznany cel", "x":rival.x, "foe":rival, "known":seen}
	var p = _card(Rect2(28,478,430,360))
	_target = p
	var hunt = goal.foe.get("index",0)==7
	heading(p,"Cel pokonany" if i>=0 and i<beaten else "Dalszy cel" if i>beaten else "Następny cel",Vector2(22,10),390)
	UI.label(u,p,goal.name,Rect2(20,56,390,56),44,UI.WARN if not goal.foe.is_empty() else UI.TEAL,"marker","left")
	if goal.foe.is_empty():
		pair(p,Rect2(22,112,384,42),"Dystans",u.num(goal.x)+" m")
		pair(p,Rect2(22,154,384,42),"Rekord",u.num(u.record())+" m")
	else:
		var face = u.pic(p,"foe%d"%goal.foe.get("art_id",goal.foe.index),Rect2(16,112,112,130))
		if not goal.known:face.modulate = Color("#4c3b45")
		pair(p,Rect2(144,112,262,42),"Dystans",u.num(goal.x)+" m")
		if goal.known:
			pair(p,Rect2(144,154,262,42),"Wysokość",u.num(goal.foe.h)+" m")
			# Z osłabionym celem pokazujemy siłę, która została do rozbicia.
			var left = u.target().power if i==beaten and not hunt and u.target().index==goal.foe.index else goal.foe.power
			pair(p,Rect2(144,196,262,42),"Siła",u.num(left))
	var text = "Każda założona część zbiera w locie własne PN. Wydasz je w drzewku."
	if hunt:text = "Leć z oazy prosto na morsa. Po trafieniu polowanie się kończy."
	elif not goal.foe.is_empty():
		if not goal.known:text = "Poznasz go po przeleceniu %s m."%u.num(maxi(0,goal.foe.x-Enemies.radar_distance(goal.foe)))
		elif i>=0 and i<beaten:text = "Droga wolna. Możesz trafić go jeszcze raz dla zabawy."
		else:
			text = "Nagroda   %s   +%d EXP   +%d PB."%[u.money(goal.foe.cash),goal.foe.xp,goal.foe.bp]
			text += " Ślad po ostatnim ciosie został. Uderz jeszcze raz!" if u.s.south_damage>0 and goal.foe.index==u.target().get("index",-1) else " Obniż lot przed celem i uderz z rozpędu."
	elif u.gear(1).type=="wirnik":text = "Śmigło rusza samo. %s pochyla do przodu, %s hamuje."%[u.controls.caption(1),u.controls.caption(0)]
	UI.text_block(u,p,text,Rect2(24,250,386,96),24,UI.GREY,"left")

# Polowania wybiera się tam, gdzie leży trasa. Wybrany mors staje się jej końcem.
func _hunts() -> void:
	var p = _card(Rect2(476,478,690,360))
	heading(p,"Polowania",Vector2(22,10),300)
	UI.label(u,p,"Serca morsa   ×%d"%u.s.hearts,Rect2(360,12,308,42),26,UI.WARN,"body","right")
	for i in Enemies.BOSSES.size():
		var boss = Enemies.BOSSES[i]
		var on = u.s.boss_id==i
		var row = UI.panel(p,Rect2(14,60+97*i,662,90),Color("#ffe58b") if on else UI.SAND,13,4 if on else 0,0)
		u.pic(row,"foe%d"%boss.art_id,Rect2(8,6,80,78))
		UI.label(u,row,boss.name,Rect2(96,2,240,38),28,UI.INK,"body","left")
		UI.label(u,row,"Wygrane  %d"%u.s.kills[i],Rect2(330,4,150,34),22,UI.GREY,"body","right")
		UI.label(u,row,"%s m   ·   wysokość %d m   ·   siła %d"%[u.num(boss.x),boss.h,boss.power],Rect2(96,34,388,28),20,UI.TEAL,"body","left")
		UI.label(u,row,"+%s   +%d EXP   +1 serce"%[u.money(boss.cash),boss.xp],Rect2(96,59,388,28),20,UI.GREY,"body","left")
		var b = UI.button(u,row,Rect2(492,15,158,56),u.meta.toggle_selection.bind(u,"boss_id",i,"expeditions"),"Zdejmij" if on else "Wyzwij",28,UI.LIGHT if on else UI.BUY)
		b.name = "Boss%d"%i
