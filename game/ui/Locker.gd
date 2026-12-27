extends "res://ui/KitPage.gd"

## Relikty, garderoba i album. Założenie części kolekcji zajmuje jedno
## naciśnięcie, a przetop wymaga potwierdzenia w osobnym oknie.
const SORTS = ["Najrzadsze","Najnowsze","Według działania"]
var tab := 0
var sort_id := 0
var selected := ""
var theme_id := 0
var field: LineEdit
var shelf: Control
var side: Control
var belt: Control
var strip: Control
var tiles := {}
var picks := {}
var window: Panel
var committing := false

func setup(game, arg: int) -> void:
	tab = clampi(arg,0,2)
	top(game,[0,2,3][tab])
	var view = u.locker_views.get(tab,{})
	sort_id = view.get("sort",0)
	selected = view.get("selected","")
	theme_id = view.get("theme",0)
	var focus: String = u.locker_focus
	var swap: bool = u.locker_swap
	u.locker_focus = ""
	u.locker_swap = false
	if focus!="":
		selected = focus
		if tab==2:theme_id = 8 if Loot.info(focus).kind=="special" else Loot.info(focus).set_id
	side = layer()
	match tab:
		0:
			belt = layer()
			_tools(view.get("query","") if focus=="" else "")
			shelf = roll(self,Rect2(372,244,794,498))
			strip = layer()
		1:
			belt = layer()
			shelf = roll(self,Rect2(496,178,670,662))
		2:
			belt = layer()
			shelf = roll(self,Rect2(372,248,794,592))
	refresh()
	if focus!="":read(focus)
	if swap and is_inside_tree():_swap_menu()
	var act_word = {0:"załóż / zdejmij",1:"załóż / zdejmij",2:"pokaż w ekwipunku"}[tab]
	var rows = [["move","przedmiot"],["accept",act_word]]
	if tab==0:rows += [["alt","przetop 10"],["search","szukaj"]]
	u.shell.hints(rows+[["sub","podzakładka"],["back","warsztat"],["fly","leć"]])

func _tools(query: String) -> void:
	field = LineEdit.new()
	field.placeholder_text = "Szukaj nazwy lub działania"
	field.clear_button_enabled = true
	field.max_length = 60
	field.position = Vector2(376,182)
	field.size = Vector2(552,52)
	field.add_theme_font_override("font",u.fonts.body)
	field.add_theme_font_size_override("font_size",25)
	var tones = {"font_color":UI.INK,"caret_color":UI.TEAL,"font_placeholder_color":Color("#726153"),"clear_button_color":UI.INK,"selection_color":UI.HONEY}
	for key in tones:field.add_theme_color_override(key,tones[key])
	var skin = UI.plate(UI.LIGHT,13,4,3)
	skin.content_margin_left = 18
	skin.content_margin_right = 12
	field.add_theme_stylebox_override("normal",skin)
	field.add_theme_stylebox_override("focus",UI.plate(Color.TRANSPARENT,13,4,0,UI.HONEY))
	add_child(field)
	field.text = query
	field.text_changed.connect(func(_text):refresh())
	field.text_submitted.connect(func(_text):field.release_focus())
	var b = UI.button(u,self,Rect2(946,182,212,52),_sort,SORTS[sort_id],25)
	b.name = "Sort"
	b.tooltip_text = "Kolejność reliktów"

func search() -> void:
	if field!=null:field.grab_focus()

func _input(ev: InputEvent) -> void:
	if field==null or not field.has_focus():return
	if ev is InputEventKey and ev.pressed and ev.keycode in [KEY_ESCAPE,KEY_DOWN]:
		field.release_focus()
		get_viewport().set_input_as_handled()

func _sort() -> void:
	sort_id = (sort_id+1)%SORTS.size()
	get_node("Sort").get_child(0).text = SORTS[sort_id]
	refresh()

func _items() -> Array:
	var found = Loot.items(1 if tab==1 else 0).duplicate()
	if tab==1:
		# Własne stroje leżą z przodu, reszta zostaje do przymierzenia.
		var mine = found.filter(func(id):return Loot.count(u.s,id)>0)
		return mine+found.filter(func(id):return Loot.count(u.s,id)<1)
	found = found.filter(func(id):return Loot.count(u.s,id)>0)
	var text = field.text.strip_edges().to_lower()
	if text!="":
		found = found.filter(func(id):
			var item = Loot.info(id)
			return " ".join([item.name,item.desc,Guide.headline(item),Guide.category(item),Loot.THEME[item.set_id]]).to_lower().contains(text)
		)
	match sort_id:
		0:found.sort_custom(func(a,b):return _key(a)>_key(b))
		1:found.sort_custom(func(a,b):return u.s.closet.order.find(a)>u.s.closet.order.find(b))
		2:found.sort_custom(func(a,b):return _group(a)<_group(b))
	return found

func _key(id: String) -> int:
	var item = Loot.info(id)
	return item.rank*100-item.set_id

func _group(id: String) -> int:
	return Guide.CATEGORIES.find(Guide.category(Loot.info(id)))*1000-_key(id)

func refresh() -> void:
	wipe(shelf)
	tiles.clear()
	if tab==2:_album()
	else:_grid()
	_side()
	if tab==0:
		_belt()
		_furnace_strip()
	elif tab==1:_mirror()
	u.locker_views[tab] = {"sort":sort_id,"selected":selected,"theme":theme_id,"query":field.text if field!=null else ""}

func _grid() -> void:
	var list = _items()
	var cols = 4 if tab==0 else 3
	var cell = Vector2(196,164) if tab==0 else Vector2(218,168)
	if selected=="" or (tab==0 and selected not in list):
		selected = "" if list.is_empty() else list[0] if tab==0 else u.s.closet.wear
	for i in list.size():
		var id = list[i]
		var n = Loot.count(u.s,id)
		var state = {"count":n,"worn":Loot.equipped(u.s,id),"chosen":id==selected,"fresh":id in u.s.closet.fresh,"missing":n<1,"pick":pick.bind(id),"accept":wear.bind(id)}
		if tab==0:state.sub = Guide.headline(Loot.info(id))
		var b = tile(shelf,id,Rect2(Vector2(6+cell.x*(i%cols),6+cell.y*floori(i/float(cols))),cell-Vector2(14,14)),state)
		tiles[id] = b
		if id==selected:b.set_meta("nav_start",true)
	shelf.custom_minimum_size = Vector2(cols*cell.x,ceili(list.size()/float(cols))*cell.y+6)
	if list.is_empty():
		var none = field==null or field.text==""
		UI.label(u,shelf,"Nie masz jeszcze reliktów" if none else "Nic nie pasuje",Rect2(0,120,780,70),46,UI.PAPER,"marker")
		UI.button(u,shelf,Rect2(215,215,350,66),u.go.bind("cargo") if none else func():
			field.text = ""
			refresh()
		,"Otwórz skrzynki" if none else "Wyczyść szukanie",30)

func pick(id: String) -> void:
	if not read(id):return
	if selected!=id:
		selected = id
		if tab!=2 and id not in tiles:return
	refresh_tiles()
	_side()
	if tab==1:_mirror()

# Zaznaczenie nie buduje półki od nowa, więc przewinięcie zostaje na miejscu.
func refresh_tiles() -> void:
	for id in tiles:
		var b = tiles[id]
		var n = Loot.count(u.s,id)
		var fill = Color("#ffe58b") if id==selected else Color("#c9f3dd") if Loot.equipped(u.s,id) else UI.PAPER if n>0 else Color("#cdb79a")
		UI.select(b,false,fill)
	u.locker_views[tab] = {"sort":sort_id,"selected":selected,"theme":theme_id,"query":field.text if field!=null else ""}

func wear(id: String) -> void:
	selected = id
	if Loot.count(u.s,id)<1:
		_find_box(id)
		return
	if tab==0 and not Loot.equipped(u.s,id) and u.s.closet.active.size()>=5:
		_swap_menu()
		return
	if toggle(id):refresh()

func _toggle(id: String) -> void:
	if toggle(id):refresh()

func _find_box(id: String) -> void:
	var item = Loot.info(id)
	if item.set_id<0 or item.kind=="special":return
	u.offer(Loot.SEASON if item.set_id==7 else "wood",0 if item.set_id==7 else item.set_id)

func _side() -> void:
	wipe(side)
	if selected=="":
		var p = UI.panel(side,Rect2(1184,182,389,556),UI.PAPER,18,5,5)
		Art.icon(u,p,Loot.preferred_box(u.s),Rect2(75,40,240,170))
		UI.label(u,p,"Skąd wziąć relikty?",Rect2(14,226,361,54),38,UI.INK,"marker")
		UI.text_block(u,p,"W każdej skrzynce jest jeden relikt. Skrzynki dostajesz za rozbite cele, medale, wyzwania i czas gry.",Rect2(28,290,333,130),25,UI.TEAL,"center")
		action(p,"Moje skrzynki",u.go.bind("cargo"),UI.HONEY)
		return
	var id = selected
	var item = Loot.info(id)
	var n = Loot.count(u.s,id)
	var worn = Loot.equipped(u.s,id)
	var p = card(side,id,Rect2(1184,182,389,556))
	if item.kind=="relic":
		UI.label(u,p,Guide.headline(item),Rect2(12,300,365,42),31,UI.TEAL)
		UI.text_block(u,p,Guide.detail(item),Rect2(24,344,341,86),21,UI.INK,"center")
	else:
		UI.text_block(u,p,item.desc,Rect2(24,308,341,96),23,UI.TEAL,"center")
	var extra = "Masz ×%d. Duplikat nie zwiększa premii."%n if n>1 and item.kind=="relic" else "Masz ×%d"%n if n else "Jeszcze go nie masz"
	if item.kind=="skin" and item.set_id<0:extra = ""
	UI.label(u,p,extra,Rect2(14,429,361,28),19,UI.GREY)
	if item.kind=="special":return
	if n<1:
		action(p,"Zobacz skrzynkę" if item.set_id>=0 else "Niedostępny",_find_box.bind(id),UI.HONEY).disabled = item.set_id<0
	elif tab==2:action(p,"Pokaż w ekwipunku",u.locate_item.bind(id),UI.HONEY)
	elif worn:
		if id!="c0":action(p,"Zdejmij",wear.bind(id),UI.LIGHT)
	elif item.kind=="relic" and u.s.closet.active.size()>=5:action(p,"Zamień relikt",_swap_menu,UI.BUY)
	else:action(p,"Załóż na miejsce %d"%(u.s.closet.active.size()+1) if item.kind=="relic" else "Załóż strój",wear.bind(id))

# Pięć miejsc na relikty, które działają w locie.
func _belt() -> void:
	wipe(belt)
	var active = u.s.closet.active
	var p = UI.panel(belt,Rect2(28,182,326,652),UI.deep(u),18,5,5)
	UI.label(u,p,"W locie  %d / 5"%active.size(),Rect2(20,12,286,50),36,UI.HONEY,"marker","left")
	for i in 5:
		var box = Rect2(14,70+i*114,298,102)
		if i>=active.size():
			UI.dashed(p,box.grow(-4),Color(UI.PAPER,.5))
			UI.label(u,p,"Wolne miejsce",box,25,UI.PAPER)
			continue
		var id = active[i]
		var item = Loot.info(id)
		var b = UI.button(u,p,box,pick.bind(id),"",24)
		b.name = "Worn%d"%i
		b.accessibility_name = item.name
		b.set_meta("pick",pick.bind(id))
		b.set_meta("accept",wear.bind(id))
		b.draw.connect(func():b.draw_style_box(UI.plate(Loot.COLORS[item.rank],7,0,0),Rect2(5,5,11,92)))
		Art.icon(u,b,id,Rect2(20,14,76,74))
		UI.label(u,b,item.name,Rect2(102,13,190,38),25,UI.INK,"body","left")
		UI.label(u,b,Guide.headline(item),Rect2(102,49,190,34),22,UI.TEAL,"body","left")
		b.tooltip_text = Guide.detail(item)

func _mirror() -> void:
	wipe(belt)
	var p = UI.panel(belt,Rect2(28,182,450,652),UI.deep(u),18,5,5)
	var id = selected if selected!="" else u.s.closet.wear
	UI.label(u,p,"Tak wyglądasz" if Loot.equipped(u.s,id) else "Przymiarka",Rect2(20,14,410,54),39,UI.HONEY,"marker")
	var glow = Control.new()
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.draw.connect(func():
		for j in 12:glow.draw_circle(Vector2(225,330),215.-j*13,Color("#ffd9960f"),true,-1,true)
		glow.draw_set_transform(Vector2(225,560),0,Vector2(1,.14))
		glow.draw_circle(Vector2.ZERO,150,Color("#1a0a1a88"),true,-1,true)
	)
	p.add_child(glow)
	Costumes.preview(u,p,Rect2(24,84,402,494),id,"primp" if u.s.get("motion",true) else "idle")
	UI.label(u,p,"Strój nie zmienia osiągów",Rect2(20,592,410,40),24,UI.PAPER)

func _album() -> void:
	wipe(belt)
	var p = UI.panel(belt,Rect2(28,182,326,652),UI.deep(u),18,5,5)
	for k in 9:
		var pool = Loot.pool("b%d"%k) if k<8 else Loot.items(3)
		var have = pool.filter(func(id):return Loot.count(u.s,id)>0).size()
		var b = UI.button(u,p,Rect2(14,13+k*70,298,62),_theme.bind(k),"",26,UI.HONEY if k==theme_id else UI.PAPER)
		b.name = "Theme%d"%k
		b.accessibility_name = Loot.THEME[k] if k<8 else "Specjalne"
		b.set_meta("pick",_theme.bind(k))
		UI.label(u,b,b.accessibility_name,Rect2(18,-1,180,60),27,UI.INK,"body","left")
		UI.label(u,b,"%d / %d"%[have,pool.size()],Rect2(190,-1,92,60),25,UI.TEAL,"body","right")
	var list = Loot.pool("b%d"%theme_id) if theme_id<8 else Loot.items(3)
	if selected not in list:selected = list[0]
	UI.label(u,belt,"Zestaw %s"%Loot.THEME[theme_id] if theme_id<8 else "Przedmioty specjalne",Rect2(380,186,560,54),42,UI.HONEY,"marker","left")
	UI.label(u,belt,"6 reliktów i 4 stroje" if theme_id<8 else "",Rect2(850,190,306,46),25,UI.PAPER,"body","right")
	for i in list.size():
		var id = list[i]
		var n = Loot.count(u.s,id)
		var state = {"count":n,"worn":Loot.equipped(u.s,id),"chosen":id==selected,"missing":n<1,"fresh":id in u.s.closet.fresh,"pick":pick.bind(id),"accept":(u.locate_item.bind(id) if n else _find_box.bind(id))}
		if Loot.info(id).kind=="relic":state.sub = Guide.headline(Loot.info(id))
		tiles[id] = tile(shelf,id,Rect2(6+196*(i%4),6+floori(i/4.)*192,182,176),state)
	shelf.custom_minimum_size = Vector2(784,ceili(list.size()/4.)*192+4)

func _theme(k: int) -> void:
	if k==theme_id:return
	theme_id = k
	selected = ""
	refresh()

# --- Piec ---

func _stock(rank: int) -> int:
	var n = 0
	for id in Loot.items(0):
		if Loot.info(id).rank==rank:n += Loot.available(u.s,id)
	return n

func _ready_rank() -> int:
	for rank in 5:
		if _stock(rank)>=10:return rank
	return -1

func _furnace_strip() -> void:
	wipe(strip)
	var p = UI.panel(strip,Rect2(376,756,782,78),UI.deep(u),15,4,4)
	var rank = _ready_rank()
	if rank>=0:
		UI.label(u,p,"Do przetopienia:  %s ×%d"%[Loot.RARITY[rank].to_lower(),_stock(rank)],Rect2(22,0,480,76),26,UI.LIGHT,"body","left")
		UI.button(u,p,Rect2(530,11,236,54),alt,"Przetop 10",29,UI.HONEY).name = "Melt"
		return
	var best = 0
	for k in 5:
		if _stock(k)>_stock(best):best = k
	UI.label(u,p,"Piec zamienia 10 reliktów jednej rzadkości na szansę na lepszy. Masz %d z 10 (%s)."%[_stock(best),Loot.RARITY[best].to_lower()],Rect2(22,0,740,76),24,UI.LIGHT,"body","left")

func alt() -> void:
	if tab!=0:return
	var rank = _ready_rank()
	if rank<0:
		u.note("Do przetopu potrzeba 10 wolnych reliktów jednej rzadkości.")
		return
	_fill(rank)
	_furnace()

# Najpierw duplikaty, żeby piec nie zabrał ostatniej sztuki bez potrzeby.
func _fill(rank: int) -> void:
	picks.clear()
	var pool = Loot.items(0).filter(func(id):return Loot.info(id).rank==rank and Loot.available(u.s,id)>0)
	while _sum()<10:
		pool.sort_custom(func(a,b):return Loot.count(u.s,a)-picks.get(a,0)>Loot.count(u.s,b)-picks.get(b,0))
		var added = false
		for id in pool:
			if picks.get(id,0)<Loot.available(u.s,id):
				picks[id] = picks.get(id,0)+1
				added = true
				break
		if not added:return

func _sum() -> int:
	var amount = 0
	for n in picks.values():amount += n
	return amount

func _rank() -> int:
	return -1 if picks.is_empty() else Loot.info(picks.keys()[0]).rank

func _close() -> void:
	if is_instance_valid(window):
		window.hide()
		window.queue_free()
	window = null

func _furnace(view_rank := -1) -> void:
	var rank = view_rank if view_rank>=0 else _rank()
	_close()
	window = UI.modal(self,_close)
	var p = UI.panel(window,Rect2(210,86,1180,728),UI.PAPER,22,6,7)
	var head = UI.panel(p,Rect2(6,6,1168,78),UI.ORANGE,15,0,0)
	UI.label(u,head,"Piec reliktów",Rect2(26,0,400,78),50,UI.INK,"marker","left")
	for k in 5:
		var n = _stock(k)
		var b = UI.button(u,p,Rect2(24+k*228,98,220,56),func():
			_fill(k)
			_furnace(k)
		,"%s  %d"%[Loot.RARITY[k],n],23,UI.HONEY if k==rank else UI.SAND)
		b.name = "Rank%d"%k
		b.disabled = n<10
		if n<10:b.modulate.a = .55
	UI.label(u,p,"W piecu  %d / 10"%_sum(),Rect2(28,164,540,44),30,UI.TEAL,"marker","left")
	UI.label(u,p,"W zapasie",Rect2(610,164,540,44),30,UI.TEAL,"marker","left")
	var stove = UI.panel(p,Rect2(24,212,552,250),Color("#77413b"),16,5,3)
	var ids = []
	for id in picks:
		for n in picks[id]:ids.append(id)
	for i in 10:
		var box = Rect2(16+i%5*105,15+floori(i/5.)*112,98,104)
		if i<ids.size():
			var id = ids[i]
			var b = UI.button(u,stove,box,func():
				picks[id] -= 1
				if picks[id]<1:picks.erase(id)
				_furnace(rank)
			,"",20)
			b.name = "Slot%d"%i
			b.accessibility_name = Loot.info(id).name
			b.tooltip_text = "Wyjmij   •   "+Loot.info(id).name
			Art.icon(u,b,id,Rect2(9,8,80,84))
		else:UI.panel(stove,box,UI.INK,12,3,0)
	var spare = Loot.items(0).filter(func(id):return Loot.info(id).rank==rank and Loot.available(u.s,id)-picks.get(id,0)>0)
	var rack = roll(p,Rect2(604,212,554,250))
	for i in spare.size():
		var id = spare[i]
		var b = UI.button(u,rack,Rect2(4+i%5*107,3+floori(i/5.)*112,100,104),func():
			if _sum()>=10:
				u.note("Najpierw wyjmij relikt z pieca.")
				return
			picks[id] = picks.get(id,0)+1
			_furnace(rank)
		,"",20)
		b.name = "Spare_"+id
		b.accessibility_name = Loot.info(id).name
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		b.tooltip_text = "Włóż   •   "+Loot.info(id).name
		Art.icon(u,b,id,Rect2(9,8,80,76))
		UI.label(u,b,"×%d"%(Loot.available(u.s,id)-picks.get(id,0)),Rect2(40,75,52,25),18,UI.INK,"body","right")
	rack.custom_minimum_size = Vector2(538,ceili(spare.size()/5.)*112+4)
	if rank>=0:UI.label(u,p,"50%%   •   Dostajesz jeden losowy relikt   •   %s"%Loot.RARITY[rank+1],Rect2(28,478,1124,46),29,UI.TEAL)
	UI.label(u,p,"50%   •   Tracisz wszystkie 10 reliktów i nie da się tego cofnąć",Rect2(28,522,1124,46),29,UI.WARN)
	var bound = picks.keys().any(func(id):return Loot.bound(u.s,id)>0)
	UI.label(u,p,"Wynik zostanie na Twoim profilu, bo wkładasz relikty z nagród." if bound else "Założone i mityczne relikty nigdy nie trafiają do pieca.",Rect2(28,568,1124,38),23,UI.GREY)
	var no = UI.button(u,p,Rect2(250,622,320,76),_close,"Zostaw",35)
	no.name = "Cancel"
	no.set_meta("nav_start",true)
	var yes = UI.button(u,p,Rect2(610,622,320,76),_commit,"Przetop 10",36,Color("#ff9769"))
	yes.name = "Commit"
	yes.disabled = _sum()!=10
	if yes.disabled:yes.modulate.a = .5

func _commit() -> void:
	if committing or _sum()!=10 or not is_instance_valid(window):return
	committing = true
	_close()
	u.melt(picks.duplicate())
	if is_inside_tree():
		committing = false
		picks.clear()
		refresh()

# --- Zamiana przy pełnych pięciu miejscach ---

func _swap_menu() -> void:
	if is_instance_valid(window) or selected=="" or u.s.closet.active.size()<5:return
	window = UI.modal(self,_close)
	var p = UI.panel(window,Rect2(400,112,800,676),UI.PAPER,22,6,7)
	var head = UI.panel(p,Rect2(6,6,788,78),UI.ORANGE,15,0,0)
	UI.label(u,head,"Który relikt zdjąć?",Rect2(20,0,748,78),46,UI.INK,"marker")
	var item = Loot.info(selected)
	UI.label(u,p,"Zakładasz:  %s   •   %s"%[item.name,Guide.headline(item)],Rect2(20,90,760,48),27,UI.TEAL)
	for i in u.s.closet.active.size():
		var id = u.s.closet.active[i]
		var old = Loot.info(id)
		var b = UI.button(u,p,Rect2(26,146+i*87,748,79),_swap.bind(id,selected),"",27,UI.SAND)
		b.name = "Swap%d"%i
		b.accessibility_name = old.name
		if i==0:b.set_meta("nav_start",true)
		Art.icon(u,b,id,Rect2(12,6,72,66))
		UI.label(u,b,old.name,Rect2(100,0,290,76),28,UI.INK,"body","left")
		UI.label(u,b,Guide.headline(old),Rect2(396,0,330,76),26,UI.TEAL,"body","right")
		b.tooltip_text = Guide.detail(old)
	UI.button(u,p,Rect2(270,590,260,62),_close,"Anuluj",30)

func _swap(old: String, next: String) -> void:
	if not is_instance_valid(window) or old not in u.s.closet.active or next!=selected:return
	var previous = u.s.duplicate(true)
	var spot = u.s.closet.active.find(old)
	var err = Loot.toggle(u.s,old)
	if not err:err = Loot.toggle(u.s,next)
	if err:
		u.s = previous
		u.note(err)
		return
	u.s.closet.active.erase(next)
	u.s.closet.active.insert(spot,next)
	_close()
	if u._store_loot(previous):
		u.sound("buy")
		refresh()
