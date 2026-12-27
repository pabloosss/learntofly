extends "res://ui/KitPage.gd"

## Zapas skrzynek, szanse i otwieranie. R otwiera wszystkie naraz, a wyniki
## trafiają na jedną listę zamiast na kilkanaście osobnych ekranów.
const Daily = preload("res://progression/DailyDrops.gd")
var types := []
var pane: Control
var timer_box: Control
var window: Panel
var today := -1

func setup(game, _arg: int) -> void:
	top(game,1)
	for id in Loot.TYPES:
		if id!=Loot.SEASON or Loot.season_active() or Loot.count(u.s,id)>0:types.append(id)
	for id in Loot.items(2):
		if id not in types and Loot.count(u.s,id)>0:types.append(id)
	pane = layer()
	timer_box = layer()
	_select(u.cargo_choice if u.cargo_choice in types else Loot.preferred_box(u.s))
	_daily()
	var timer = Timer.new()
	timer.timeout.connect(_daily)
	add_child(timer)
	timer.start()
	u.shell.hints([["updown","skrzynka"],["accept","otwórz 1"],["alt","otwórz wszystkie"],["sub","podzakładka"],["back","warsztat"],["fly","leć"]])
	if not u.haul.is_empty():
		_summary(u.haul)
		u.haul = []

func _select(id: String) -> void:
	if u.cargo_choice==id and pane.get_child_count():return
	u.cargo_choice = id
	wipe(pane)
	var shelf = roll(pane,Rect2(22,176,342,520))
	for i in types.size():
		var key = types[i]
		var n = Loot.count(u.s,key)
		var item = Loot.info(key)
		var b = UI.button(u,shelf,Rect2(6,6+i*128,324,114),_select.bind(key),"",28,Color("#ffe58b") if key==id else UI.PAPER if n else Color("#cdb79a"))
		b.name = "Box_"+key
		b.accessibility_name = item.name
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		b.set_meta("pick",_select.bind(key))
		b.set_meta("accept",accept)
		if key==id:b.set_meta("nav_start",true)
		var icon = Art.icon(u,b,key,Rect2(10,9,120,94))
		if n<1:icon.modulate.a = .6
		var title = Loot.TITLES[item.set_id-8] if item.set_id>=8 else Loot.THEME[item.set_id]
		UI.label(u,b,title,Rect2(136,14,180,46),32,UI.INK,"marker","left")
		UI.label(u,b,"×%d"%n if n else "Brak",Rect2(136,58,176,38),26,UI.TEAL if n else UI.GREY,"body","left")
	shelf.custom_minimum_size = Vector2(334,types.size()*128+4)
	UI.button(u,pane,Rect2(28,710,324,58),_log,"Historia otwarć",27).name = "History"
	_stage(id)
	_odds(id)

func _stage(id: String) -> void:
	var n = Loot.count(u.s,id)
	var p = UI.panel(pane,Rect2(376,182,752,586),UI.deep(u),18,5,5)
	p.draw.connect(func():
		for j in 12:p.draw_circle(Vector2(376,268),225.-j*13,Color("#ffc05a12"),true,-1,true)
	)
	UI.label(u,p,Loot.info(id).name,Rect2(20,16,712,66),51,UI.HONEY,"marker")
	var icon = Art.icon(u,p,id,Rect2(186,92,380,270))
	icon.pivot_offset = icon.size*.5
	if u.s.motion:
		icon.scale = Vector2.ONE*.88
		icon.create_tween().tween_property(icon,"scale",Vector2.ONE,.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	UI.label(u,p,"Jeden relikt z %d i 1%% szansy na strój. Bez klucza."%(Loot.sets_for(id).size()*6),Rect2(20,378,712,44),26,UI.PAPER)
	if n<1:
		var way = "Za pierwszy lot na 1 km w każdym tygodniu wydarzenia" if id==Loot.SEASON else "Zdobędziesz ją za rozbite cele, medale, wyzwania i czas gry"
		UI.label(u,p,way,Rect2(20,424,712,38),23,UI.HONEY)
		UI.button(u,p,Rect2(206,486,340,72),u.go.bind("tasks"),"Zobacz zadania",31)
		return
	if Loot.bound(u.s,id)>0:UI.label(u,p,"Nagroda z tej skrzynki zostanie na Twoim profilu",Rect2(20,424,712,36),22,UI.HONEY)
	var many = n>1
	var one = UI.button(u,p,Rect2(62 if many else 206,482,300 if many else 340,76),u.open_owned.bind(id),"Otwórz 1",36,UI.HONEY)
	one.name = "OpenOne"
	if many:UI.button(u,p,Rect2(390,482,300,76),alt,"Otwórz %d naraz"%mini(u.HAUL,n),34,UI.BUY).name = "OpenAll"

func accept() -> void:
	if Loot.count(u.s,u.cargo_choice)>0:u.open_owned(u.cargo_choice)
	else:u.note("Nie masz takiej skrzynki.")

func alt() -> void:
	match Loot.count(u.s,u.cargo_choice):
		0:u.note("Nie masz takiej skrzynki.")
		1:u.open_owned(u.cargo_choice)
		_:u.open_many(u.cargo_choice)

func _odds(id: String) -> void:
	var p = UI.panel(pane,Rect2(1152,182,421,434),UI.PAPER,18,5,5)
	UI.label(u,p,"Szanse na relikt",Rect2(18,10,385,54),36,UI.INK,"marker","left")
	var table = Loot.weights(id)
	for i in 6:
		var y = 70+i*47
		UI.label(u,p,Loot.RARITY[i],Rect2(18,y,160,40),24,UI.INK,"body","left")
		UI.meter(p,Rect2(186,y+10,122,20),maxf(.02,sqrt(table[i]/float(table.max()))) if table[i]<table.max() else 1.,Loot.COLORS[i])
		var share = ("%s%%"%String.num(table[i]/100.,1)).replace(".",",").replace(",0%","%")
		UI.label(u,p,share,Rect2(316,y,88,40),25,UI.TEAL,"body","right")
	UI.button(u,p,Rect2(18,360,385,56),u.offer.bind(id),"Lista wszystkich nagród",26).name = "Odds"

func _daily() -> void:
	if not is_inside_tree():return
	var d = Daily.progress(u.s)
	if today>=0 and today!=d.day:
		u.go("cargo")
		return
	today = d.day
	wipe(timer_box)
	var p = UI.panel(timer_box,Rect2(1152,632,421,118),UI.deep(u),15,4,4)
	var full = d.taken>=Daily.MINUTES.size()
	UI.label(u,p,"Komplet skrzynek za czas gry" if full else "Następna skrzynka za grę:  "+Daily.remaining(d),Rect2(18,6,385,42),25,UI.LIGHT,"body","left")
	for i in Daily.MINUTES.size():UI.meter(p,Rect2(18+i*78,52,70,20),Daily.segment(d,i),UI.GREEN)
	UI.label(u,p,"Dziś %d z %d   •   nowe o 00:00 UTC"%[d.taken,Daily.MINUTES.size()],Rect2(18,76,385,32),20,UI.HONEY,"body","left")

func _close() -> void:
	if is_instance_valid(window):
		window.hide()
		window.queue_free()
	window = null

func _frame(title: String, box: Rect2) -> Panel:
	_close()
	window = UI.modal(self,_close)
	var p = UI.panel(window,box,UI.PAPER,22,6,7)
	var head = UI.panel(p,Rect2(6,6,box.size.x-12,78),UI.ORANGE,15,0,0)
	UI.label(u,head,title,Rect2(26,0,box.size.x-160,78),48,UI.INK,"marker","left")
	var x = UI.button(u,head,Rect2(box.size.x-82,12,54,54),_close,"×",38)
	x.accessibility_name = "Zamknij"
	return p

# Wszystkie nagrody z jednego otwarcia, od najrzadszej.
func _summary(rows: Array) -> void:
	var found = {}
	var fresh = {}
	for row in rows:
		for id in row.prizes:
			found[id] = found.get(id,0)+1
			if id in row.new_items:fresh[id] = true
	var ids = found.keys()
	ids.sort_custom(func(a,b):return Loot.info(a).rank>Loot.info(b).rank)
	var p = _frame("Otwarte skrzynki:  %d"%rows.size(),Rect2(210,84,1180,732))
	UI.label(u,p,"Nowe przedmioty:  %d"%fresh.size(),Rect2(640,6,440,78),29,UI.INK,"body","right")
	var shelf = roll(p,Rect2(26,98,1134,524))
	for i in ids.size():
		var id = ids[i]
		var item = Loot.info(id)
		var state = {"count":found[id],"fresh":fresh.has(id),"pick":u.locate_item.bind(id),"sub":Guide.headline(item) if item.kind=="relic" else "Strój"}
		var b = tile(shelf,id,Rect2(6+i%6*186,6+floori(i/6.)*172,174,158),state)
		b.remove_meta("pick")
		b.tooltip_text = Guide.detail(item) if item.kind=="relic" else item.desc
	shelf.custom_minimum_size = Vector2(1116,ceili(ids.size()/6.)*172+4)
	UI.button(u,p,Rect2(210,638,360,72),u.go.bind("locker"),"Załóż relikty",32)
	var ok = UI.button(u,p,Rect2(610,638,360,72),_close,"Super!",36,UI.BUY)
	ok.name = "Ok"
	ok.set_meta("nav_start",true)

func _log() -> void:
	var recent = u.s.closet.get("history",[])
	var p = _frame("Historia otwarć",Rect2(170,70,1260,762))
	UI.label(u,p,"Łącznie otwarto  %s"%u.num(u.s.opened),Rect2(700,6,460,78),29,UI.INK,"body","right")
	if recent.is_empty():
		Art.icon(u,p,"gold",Rect2(430,150,400,250))
		UI.label(u,p,"Tu trafiają wyniki ośmiu ostatnich otwarć",Rect2(30,450,1200,70),40,UI.TEAL,"marker")
		return
	for i in recent.size():
		var row = recent[i]
		var band = UI.panel(p,Rect2(22,94+i*81,1216,75),UI.SAND if i%2 else Color("#f9e8c6"),11,0,0)
		Art.icon(u,band,row.source,Rect2(12,5,86,64))
		UI.label(u,band,Loot.info(row.source).name,Rect2(106,4,250,66),24,UI.INK,"body","left")
		for j in row.prizes.size():
			var id = row.prizes[j]
			var item = Loot.info(id)
			var b = UI.button(u,band,Rect2(366+j*424,2,414,71),u.locate_item.bind(id),"",24,Color.TRANSPARENT)
			b.add_theme_stylebox_override("hover",UI.plate(Color("#ffffff55"),11,3,0,UI.TEAL))
			b.accessibility_name = item.name
			Art.icon(u,b,id,Rect2(4,2,76,67))
			UI.label(u,b,item.name,Rect2(86,0,320,42),27,UI.INK,"body","left")
			UI.label(u,b,Loot.RARITY[item.rank]+("   •   Nowy" if id in row.new_items else "   •   Duplikat"),Rect2(86,36,320,32),21,UI.TEAL,"body","left")
