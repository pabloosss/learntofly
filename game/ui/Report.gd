extends Control

## Wyniki każdego lotu. Kampania, pojedynek i tryby mają ten sam układ, zmienia
## się tylko prawa kolumna tabeli. Spacja powtarza lot, Enter wraca do warsztatu.
const UI = preload("res://ui/FarmUI.gd")
const Shell = preload("res://ui/Shell.gd")
const RouteMap = preload("res://ui/RouteMap.gd")
const Art = preload("res://ui/TreasureArt.gd")
const Daily = preload("res://progression/DailyDrops.gd")
const Pilot = preload("res://ui/ResultPilot.gd")
const STATS = ["distance","altitude","duration","speed"]
const NAMES = ["Dystans","Wysokość","Lot + ślizg","Prędkość maks."]
const UNITS = [" m"," m"," s"," km/h"]
const TINTS = ["#9fd9e2","#a4e2b6","#c6bfea","#ffcf8c"]
var u
var r: Dictionary

static func finish_pose(result: Dictionary) -> String:
	if result.get("won",false) or result.get("new_record",false) or result.get("boss",false):return "win"
	return "land" if result.get("soft",false) else "crash"

func setup(game, _arg: int) -> void:
	u = game
	r = u.result
	Shell.scenery(u,self)
	_header()
	if r.get("mode","")=="arcade":_points()
	else:
		var map = RouteMap.new()
		map.position = Vector2(35,106)
		add_child(map)
		map.setup(u,r.distance,"Ten lot  %s m"%u.num(r.distance),Callable(),r.get("mode","")=="classic")
	_table()
	_side()
	_buttons()

func accept() -> void:
	u.after_results()

func _header() -> void:
	var bar = UI.panel(self,Rect2(-8,-8,1616,96),Color("#0e3047") if u.s.act==2 else Color("#381a30"),0,4,4)
	var mode = r.get("mode","")
	var place = {"arcade":"Arcade","classic":"Tryb klasyczny","series":"Seria  ×%d"%r.get("combo",0)}.get(mode,"Akt II  ·  Antarktyda" if u.s.act==2 else "Akt I  ·  Na południe")
	if u.duo:place = "Pojedynek"
	UI.label(u,bar,place,Rect2(36,14,400,70),31,UI.BUY,"marker","left")
	var title = "Nowy rekord!" if r.new_record else "Po locie"
	if r.won:title = "Biegun zdobyty!" if u.s.act==2 else "Na miejscu!"
	if r.get("boss",false):title = "Mors pokonany!"
	if u.duo:
		title = "Remis!" if is_equal_approx(r.distance,u.first.distance) else "Wygrywa gracz %d!"%(1 if u.first.distance>r.distance else 2)
	UI.label(u,bar,title,Rect2(440,6,736,86),62,UI.HONEY,"marker")
	UI.label(u,bar,"Dzień "+u.num(r.day) if not u.duo and mode!="arcade" else "",Rect2(1230,14,342,70),34,UI.PAPER,"marker","right")

func _points() -> void:
	var p = UI.panel(self,Rect2(35,106,1530,278),UI.PAPER,18,6,6)
	u.pic(p,"rocket",Rect2(70,38,260,200))
	UI.label(u,p,"%s pkt"%u.num(r.cash),Rect2(380,40,760,130),104,UI.TEAL,"marker")
	UI.label(u,p,"Rekord  %s pkt"%u.num(u.modes.sheet(u.s).score),Rect2(380,168,760,60),36,UI.INK)
	u.pic(p,"cup",Rect2(1210,38,240,200))

func value(result: Dictionary, i: int) -> String:
	if STATS[i]=="duration":
		var air = snappedf(result.airborne,.1)
		var roll = snappedf(maxf(0.,result.duration-air),.1)
		return ("%.1f + %.1f s"%[air,roll]).replace(".",",")
	return u.num(result[STATS[i]])+UNITS[i]

func _table() -> void:
	var p = UI.panel(self,Rect2(28,402,832,342),UI.PAPER,18,5,5)
	var mode = r.get("mode","")
	var duel = u.duo!=0
	UI.label(u,p,"Wyniki",Rect2(24,4,260,54),38,UI.INK,"marker","left")
	UI.label(u,p,"Gracz 2" if duel else "",Rect2(330,8,220,46),26,UI.GREY,"body","right")
	UI.label(u,p,"Gracz 1" if duel else "Punkty" if mode=="arcade" else "Seria" if mode=="series" else "Zarobek",Rect2(566,8,238,46),26,UI.GREY,"body","right")
	for i in 4:
		var y = 60+52*i
		var amount = float(r[STATS[i]])
		var limit = maxf(1.,maxf(amount,float(u.first[STATS[i]]) if duel else float(u.s.best[i])))
		UI.panel(p,Rect2(18,y,796,46),UI.SAND,10,0,0)
		var fill = UI.panel(p,Rect2(18,y,maxf(12.,796.*amount/limit),46),Color(TINTS[i]),10,0,0)
		if u.s.motion:
			fill.pivot_offset = Vector2.ZERO
			fill.scale.x = .01
			fill.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(fill,"scale:x",1.,.34+.09*i)
		var wet = r.depth>0 or (duel and u.first.depth>0)
		UI.label(u,p,"Lot + woda" if i==2 and wet else NAMES[i],Rect2(32,y-1,260,46),27,UI.INK,"body","left")
		UI.label(u,p,value(r,i),Rect2(290,y-1,262,46),28,UI.INK,"body","right")
		var other = value(u.first,i) if duel else "+%s pkt"%u.num(r.pays[i]) if mode=="arcade" else "+"+u.money(r.pays[i])
		if mode=="series":other = ["Trafienia  ×%d"%r.combo,"Obroty  ×%d"%r.spins,"Odbicia  ×%d"%r.skips,"Siła  %d"%r.impact][i]
		UI.label(u,p,other,Rect2(560,y-1,242,46),28,UI.TEAL,"body","right")
	if duel:
		UI.label(u,p,"Różnica  %s m"%u.num(absf(r.distance-u.first.distance)),Rect2(30,270,772,60),37,UI.TEAL,"marker")
		return
	var gain = []
	if mode=="":gain.append("+%s EXP"%u.num(r.xp))
	if r.bp>0:gain.append("+%s PB"%u.num(r.bp))
	if r.spins>0 and mode!="series":gain.append("Obroty ×%d"%r.spins)
	if r.get("challenge_cash",0)>0:gain.append("Zadania +"+u.money(r.challenge_cash))
	UI.label(u,p,"     ".join(gain),Rect2(30,274,440,52),25,UI.TEAL,"body","left")
	UI.label(u,p,"Razem   %s"%(u.num(r.cash)+" pkt" if mode=="arcade" else u.money(r.cash)),Rect2(470,270,334,60),41,UI.INK,"marker","right")

func _side() -> void:
	var p = UI.panel(self,Rect2(878,402,697,342),UI.PAPER,18,5,5)
	var y = 12.
	if r.has("pn"):
		UI.panel(p,Rect2(16,14,665,56),Color("#c9f3dd"),12,0,0)
		UI.label(u,p,"+%s PN na każdą część"%u.num(r.pn),Rect2(26,14,390,54),28,UI.TEAL,"body","left")
		UI.label(u,p,"+%s wolnych PN"%u.num(r.free_pn),Rect2(410,14,260,54),28,UI.TEAL,"body","right")
		y = 78.
	var drops: Dictionary = r.get("box_drops",{})
	var bird_box = Rect2(16,y,665,236-y)
	if drops.is_empty():
		_bird(p,Vector2(348,214),1.)
	else:
		_bird(p,Vector2(560,214),1.)
		bird_box = Rect2(16,y,430,238-y)
		var block = UI.panel(p,bird_box,Color("#ffdf9b"),14,4,0)
		var count = 0
		for n in drops.values():count += n
		var step = minf(118.,220./drops.size())
		for j in drops.size():
			var id = drops.keys()[j]
			var h = bird_box.size.y
			var icon = Art.icon(u,block,id,Rect2(12+step*j,(h-108)*.5-10,step,92))
			_appear(icon,.08*j)
			UI.label(u,block,"×%d"%drops[id],Rect2(12+step*j,h-46,step,38),25,UI.INK,"marker")
		UI.label(u,block,"Skrzynki +%d"%count,Rect2(228,bird_box.size.y*.5-64,190,48),29,UI.INK,"marker")
		if r.won or u.s.epilogue:UI.label(u,block,"W ekwipunku",Rect2(228,bird_box.size.y*.5-8,190,52),25,UI.TEAL)
		else:UI.button(u,block,Rect2(232,bird_box.size.y*.5-8,182,56),u.open_flight_boxes,"Otwórz",28,UI.HONEY).name = "Boxes"
	var unlocks = r.get("unlocks",[])
	var low = 246.
	if not unlocks.is_empty():
		UI.button(u,p,Rect2(16,248,665,40),_unlocks,"Osiągnięcia i nagrody   %d   ›"%unlocks.size(),24,UI.BUY).name = "Unlocks"
		low = 292.
	var note = r.message
	if note.is_empty() and not u.duo:
		var daily = Daily.progress(u.s)
		note = "Dzienny limit skrzynek zdobyty."
		if daily.taken<Daily.MINUTES.size():
			var mins = maxi(0,ceili(Daily.MINUTES[daily.taken]-daily.ms/60000.))
			note = "Następna skrzynka za %d min gry."%mins if mins>0 else "Skrzynka gotowa do zdobycia."
	UI.text_block(u,p,note,Rect2(24,low,649,332-low),24,UI.INK,"center")

func _bird(p, at: Vector2, factor: float) -> void:
	var mood = finish_pose(r)
	if u.duo:mood = "win" if r.distance>u.first.distance else "land"
	if u.s.motion:
		var bird = Pilot.new()
		bird.play(p,r,mood,u.platform.visual(u.s))
		bird.position = at
		bird.scale = Vector2.ONE*factor
	else:
		u.pic(p,"bird0" if r.won else "bird5" if r.new_record else "bird11",Rect2(at.x-120,at.y-122,240,124))

func _appear(icon: Control, delay: float) -> void:
	if not u.s.motion:return
	icon.pivot_offset = icon.size*.5
	icon.scale = Vector2.ONE*.62
	icon.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(icon,"scale",Vector2.ONE,.42).set_delay(delay)

func _buttons() -> void:
	var mode = r.get("mode","")
	var forward = r.won and not u.duo and mode=="" or u.s.epilogue
	if not forward:
		var word = "Tryby lotu" if mode=="series" else "Zestaw" if mode!="" else "Warsztat"
		if u.duo and u.save_slot<0 and u.saving:word = "Menu"
		var b = UI.button(u,self,Rect2(28,764,330,78),u.after_results,word,36,UI.HONEY)
		b.name = "Back"
		b.set_meta("nav_start",true)
		if r.has("pn"):UI.button(u,self,Rect2(376,764,330,78),u.open_tree.bind(1,u.s.gear[1]),"Drzewko",36,UI.BUY).name = "Tree"
	var again = "Rewanż!" if u.duo else "JESZCZE RAZ!"
	var arrow = Shell.arrow(u,self,"DALEJ!" if forward else again,"",u.after_results if forward else u.retry)
	arrow.get_node("Goal").text = "" if forward else "Ten sam sprzęt" if u.duo or mode!="" else Shell.Route.goal(u).name+"  ·  "+u.num(Shell.Route.goal(u).x)+" m"
	var strip = Control.new()
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(strip)
	strip.draw.connect(func():
		var keys = [["Y" if u.nav.pad else "Spacja","dalej" if forward else "jeszcze raz"]]
		if not forward:keys.append(["A" if u.nav.pad else "Enter","wróć"])
		var x = 34.
		for k in keys:
			x += UI.keycap(strip,u.fonts.body,Vector2(x,860),k[0],UI.LIGHT,28.)+9
			strip.draw_string(u.fonts.body,Vector2(x,882),tr(k[1]),HORIZONTAL_ALIGNMENT_LEFT,-1,22,UI.LIGHT)
			x += u.fonts.body.get_string_size(tr(k[1]),HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+24
	)

func _unlocks() -> void:
	var veil: Panel
	veil = UI.modal(self,func():veil.queue_free())
	var p = UI.panel(veil,Rect2(290,120,1020,660),UI.PAPER,20,6,6)
	UI.panel(p,Rect2(6,6,1008,74),UI.ORANGE,13,0,0)
	UI.label(u,p,"Zdobyte w tym locie",Rect2(28,6,640,74),42,UI.INK,"marker","left")
	var list = ScrollContainer.new()
	list.position = Vector2(24,94)
	list.size = Vector2(972,454)
	list.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	p.add_child(list)
	var box = Control.new()
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	list.add_child(box)
	for i in r.unlocks.size():
		var row = UI.panel(box,Rect2(4+(i%2)*478,4+floori(i*.5)*60,468,52),UI.SAND,10,0,0)
		UI.tick(row,Vector2(14,14),22)
		UI.label(u,row,r.unlocks[i],Rect2(50,0,410,50),25,UI.INK,"body","left")
	box.custom_minimum_size = Vector2(956,ceili(r.unlocks.size()*.5)*60+8)
	UI.label(u,p,"Wyzwania  +%s        Zdobyte PB  +%d"%[u.money(r.get("challenge_cash",0)),r.bp],Rect2(30,570,600,64),28,UI.TEAL,"body","left")
	var b = UI.button(u,p,Rect2(740,566,250,70),func():veil.queue_free(),"Zamknij",32,UI.HONEY)
	b.set_meta("nav_start",true)
