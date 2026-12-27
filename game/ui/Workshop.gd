extends "res://ui/Page.gd"

const World = preload("res://world/World.gd")
const Enemies = preload("res://enemies/Enemies.gd")

## Papierowy warsztat, karta wyprawy i rozliczenie na tym samym blacie.
## Main przechowuje rozgrywkę. Tutaj zmienia się wyłącznie strona katalogu.

const SLOTS = ["Pojazd", "Skrzydła", "Dopalacz", "Gadżet"]
const TITLES = ["Pojazdy", "Skrzydła", "Dopalacze", "Gadżety"]
const Wardrobe=preload("res://render/Costumes.gd")
const ResultPilot = preload("res://ui/ResultPilot.gd")
const Barn = preload("res://ui/Barn.gd")
const PolarReport = preload("res://ui/PolarReport.gd")
const FarmUI = preload("res://ui/FarmUI.gd")
const FLIGHT_TIPS = [
	"Tracisz prędkość? Opuść dziób i nabierz rozpędu.",
	"Przed lądowaniem wciśnij S. Wyrównasz lot i potoczysz się dalej.",
	"Lekkie ruchy wystarczą. Puść A lub D, by utrzymać kąt lotu.",
	"Blisko poziomu łagodnie szybujesz. W górę tracisz prędkość."
]
const Equipment = preload("res://progression/Equipment.gd")
const CATEGORIES = ["Dystans", "Wysokość", "Lot + ślizg", "Prędkość maks."]
const UNITS = [" m", " m", " s", " km/h"]
const STATS = ["distance", "altitude", "duration", "speed"]
const PAINTS = ["#9adbe9b3", "#9fdcadbb", "#bcbbe3ac", "#fac37dae"]
const PER_PAGE = 3
const WINGS_PER_PAGE = 4
const WING_SECTIONS = [["Szybowce", 0], ["Wirniki", 3], ["Specjalne", 4]]
# Układ książki jest niezależny od indeksów w zapisie i atlasie grafik.
const WING_ORDER = [
	"napkin", "bag", "kite", "cloth",
	"duck", "dune", "sail", "alba",
	"ray", "stork", "condor", "bat",
	"mill", "rotor", "gyro", "mixer",
	"dragon", "omega_wing", "heli"
]

func show_page(u, page: String, arg: int) -> void:
	if page in ["ready","results"]:
		if u.s.act==2 and not u.duo and not u.modes.mode:
			var report=PolarReport.new()
			FarmUI.mount(u,report)
			report.show_page(u,page=="results")
			return
		if page=="results":PolarReport.attach_tag(u,u.result)
	match page:
		"work": _work(u)
		"ready": _plan(u)
		"catalog": _catalog(u, clampi(arg, 0, 3))
		"results": _results(u)

# Na jednej linii mieszczą się też nazwy z ulepszeniem i wysokie kwoty z Aktu II.
func _fit(label, value, size, width):
	var font = label.get_theme_font("font")
	var fitted = fit_size(font, value, size, width - 3.0, 14)
	label.add_theme_font_size_override("font_size", fitted)
	label.text = value
	label.size.x = width

# Wiersz ceny lub przycisk ulepszenia ma pozostać wolny również
# przy dłuższych opisach i podczas podglądu modelu.
func _description(label, value, size, height):
	var font=label.get_theme_font("font")
	var fitted=size
	while fitted>14:
		var block=font.get_multiline_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, label.size.x-3, fitted)
		if block.y<=height+3:break
		fitted-=1
	label.add_theme_font_size_override("font_size", fitted)
	label.text=value
	label.size.y=height

func _row(u, root, value: String, box: Rect2, size: int, face="body", color=INK, align="left") -> Label:
	var label: Label = u.txt(root, value, box, size, face, color, align)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_fit(label, value, size, box.size.x)
	label.size = box.size
	label.position = box.position
	return label

func _ink(root, points: Array, width=2.0, color=INK) -> Line2D:
	var pen = Line2D.new()
	pen.points = PackedVector2Array(points)
	pen.width = width
	pen.antialiased = true
	pen.default_color = Color(color)
	pen.begin_cap_mode = Line2D.LINE_CAP_ROUND
	pen.end_cap_mode = Line2D.LINE_CAP_ROUND
	root.add_child(pen)
	return pen

func _dash(root, y: float, left: float, right: float) -> void:
	var pen = Node2D.new()
	root.add_child(pen)
	pen.draw.connect(func():
		pen.draw_dashed_line(Vector2(left, y), Vector2(right, y + 1), Color("#43545d70"), 1.5, 6.0)
	)

func _fly(u, root, box: Rect2, title: String, cb: Callable, size: int) -> void:
	var button = u.btn(root, "", box, cb, size, "go")
	var dim = minf(box.size.x * 0.19, 62)
	var margin = maxf(14, box.size.x * 0.058)
	var icon=Node2D.new()
	button.add_child(icon)
	icon.position=Vector2(margin,(box.size.y-dim)*.5)
	icon.draw.connect(func():
		icon.draw_set_transform(Vector2.ZERO,0,Vector2.ONE*dim/60.0)
		u.Draft.polygon(icon,[1,24,57,3,44,55,26,38,14,46,16,30],Color("#fffce1"),Color("#183747"),2.5)
		u.Draft.polygon(icon,[14,46,17,30,57,3,23,35],Color("#78c3d7"),Color("#183747"),1.65)
		icon.draw_line(Vector2(23,35),Vector2(29,41),Color("#183747"),2,true)
	)
	var text_x = dim + margin + 6
	var title_ink=_row(u, button, title, Rect2(text_x, 0, box.size.x - text_x - margin, box.size.y), size, "marker", "#fff9db", "center")
	title_ink.add_theme_color_override("font_outline_color",Color("#211935"))
	title_ink.add_theme_constant_override("outline_size",5)

func _name(u, item) -> String:
	var power = int(u.s.ench.get(item.id, 0)) if u.s.act==2 else 0
	return item.name + (" +%d" % power if power > 0 else "")

func saves(u) -> void:
	var title=u.paper(Rect2(303,31,674,107),-1.6,"grid","tape")
	_row(u,title,"Nowa gra" if u.new_only else "Wybierz zapis",Rect2(27,8,453,90),70,"hand",BLUE,"center")
	u.pic(title,"path",Rect2(471,20,169,72))
	var first_free=-1
	u.default_slot=-1 if u.new_only else u._last_slot()
	for i in u.SaveSlots.NAMES.size():
		var info=u._slot_info(i)
		if info.is_empty() and first_free<0:first_free=i
		_save_card(u,i,info)
	if u.default_slot<0:u.default_slot=first_free
	var hint=u.paper(Rect2(236,692,808,73),.6,"yellow","")
	var msg="Gra zapisuje postęp po każdym locie i zakupie."
	if u.new_only:
		msg="Wybierz wolne miejsce." if first_free>=0 else "Brak wolnych miejsc. Wczytaj grę i wyzeruj wybrany zapis w ustawieniach."
	_row(u,hint,msg,Rect2(21,3,766,65),33,"hand",INK,"center")
	u.btn(u,"Wróć",Rect2(1072,697,170,64),u.go.bind(u.slots_origin),37,"back")

func _save_card(u,i,info) -> void:
	var active=i==u.save_slot
	var data=info.get("data",{})
	var broken=info.get("damaged",false)
	var card=u.paper(Rect2(55+i*399,[173,159,171][i],370,488),[-2.2,1.3,-1.2][i],"photo","pin")
	_row(u,card,"Zapis %d"%(i+1),Rect2(18,16,334,70),50,"hand",BLUE,"center")
	var picture=["photo","running","oasis"][i]
	if not data.is_empty():
		picture="polar" if data.act==2 else ("running" if data.cleared>0 else "photo")
	u.pic(card,picture,Rect2(23,87,324,213))
	_dash(card,309,24,346)
	if broken:
		_row(u,card,"Nie można wczytać",Rect2(17,320,336,55),34,"hand",RED,"center")
		_row(u,card,"Brak sprawnej kopii zapasowej",Rect2(16,386,338,62),24,"body",INK,"center")
		return
	if data.is_empty():
		_row(u,card,"Wolne miejsce",Rect2(18,319,334,71),38,"hand",GREY,"center")
	else:
		var act="Akt II" if data.act==2 else "Akt I"
		var dist=data.get("polar" if data.act==2 else "record",0)
		var caption="%s   ·   Dzień %d"%[act,u.progress.day(data)]
		if info.get("backup",false):caption+="   ·   Kopia"
		_row(u,card,caption,Rect2(15,312,340,43),32,"hand",TEAL,"center")
		_row(u,card,"Rekord  %s m    •    %s"%[u.num(dist),u.money(data.cash)],Rect2(16,355,338,38),24,"body",INK,"center")
	if u.new_only and not data.is_empty():
		_row(u,card,"Zajęte",Rect2(37,402,296,65),34,"hand",GREY,"center")
		return
	var action="Wróć do gry" if active else ("Nowa gra" if data.is_empty() else "Wczytaj")
	u.btn(card,action,Rect2(37,402,296,65),u._choose_slot.bind(i),41,"back" if active else "go")

func _work(u) -> void:
	var scene=Barn.new()
	u.barn_scene=scene
	FarmUI.mount(u,scene)
	scene.setup(u)

func _catalog_order(items: Array, slot: int) -> Array:
	var order = Equipment.part_order(slot,items)
	if slot == 1:
		order.sort_custom(func(a, b): return WING_ORDER.find(items[a].id) < WING_ORDER.find(items[b].id))
	return order

# Karta przechowuje indeksy w stałym katalogu. Zmiana sortowania nie
# przestawia sprzętu w zapisie ani kluczy badań. Grupy zaczynają nową stronę.
func _sheets(items:Array,slot:int)->Array:
	var sheets=[]
	var limit=WINGS_PER_PAGE if slot==1 else PER_PAGE
	for i in _catalog_order(items,slot):
		var group=Equipment.category(items[i]) if slot==3 else 0
		if sheets.is_empty() or sheets.back().group!=group or sheets.back().rows.size()==limit:
			sheets.append({"group":group,"rows":[]})
		sheets.back().rows.append(i)
	return sheets

func page_for(items:Array,slot:int,index:int)->int:
	var sheets=_sheets(items,slot)
	return sheets.find_custom(func(sheet):return index in sheet.rows)

func _open_catalog(u, slot: int) -> void:
	_turn_page(u,slot,page_for(u.kit[slot],slot,u.s.gear[slot]))

func _turn_page(u, slot: int, page: int) -> void:
	u.last_page = page
	u.go("catalog", slot)

func _catalog(u, slot: int) -> void:
	var items: Array = u.kit[slot]
	var sheets=_sheets(items,slot)
	var pages=sheets.size()
	var current = clampi(int(u.last_page), 0, pages - 1)
	u.last_page = current
	var group=sheets[current].group
	var start=sheets.find_custom(func(sheet):return sheet.group==group)
	var count=sheets.filter(func(sheet):return sheet.group==group).size()
	var book = u.paper(Rect2(126, 91, 1028, 644), -1.7, "book")
	for i in range(4):
		var style = "active" if slot == i else "tab"
		u.btn(book, SLOTS[i], Rect2(11 + 156 * i, -47, 150, 55), _open_catalog.bind(u, i), 33, style)
	u.btn(book, "Wróć", Rect2(940, -22, 151, 59), u.go.bind("work"), 34, "back")
	if slot == 1:
		for i in WING_SECTIONS.size():
			var section = WING_SECTIONS[i]
			var until = WING_SECTIONS[i + 1][1] if i + 1 < WING_SECTIONS.size() else pages
			var selected = current >= section[1] and current < until
			u.btn(book, section[0], Rect2(27 + 154 * i, 30, 144, 56), _turn_page.bind(u, slot, section[1]), 32, "active" if selected else "tab")
	elif slot==3:
		var names=Equipment.GROUPS
		for i in names.size():
			var first=sheets.find_custom(func(sheet):return sheet.group==i)
			if first<0:continue
			var x=[24,120,223,323][i]
			var w=[91,98,95,156][i]
			u.btn(book,names[i],Rect2(x,25,w,49),_turn_page.bind(u,slot,first),28,"active" if i==group else "tab")
		_row(u,book,["Szybowanie i odbicia","Paliwo i ciąg","Siła przy każdym trafieniu","Moc na jedno trafienie"][group],Rect2(29,75,448,29),21,"body",TEAL,"center")
		if u.s.gear[3]!=0:u.btn(book,"Zdejmij",Rect2(653,-47,148,55),u.equip.bind(3,0),30,"tab")
	else:
		_row(u, book, TITLES[slot], Rect2(22, 28, 464, 83), 66, "hand", BLUE, "center")
	var worn = u.gear(slot)
	var drawing=Node2D.new()
	book.add_child(drawing)
	drawing.draw.connect(func():
		u.Draft.plate(drawing,Rect2(29,106,448,243),Color("#c8e3e7"),true)
	)
	var photo = u.gear_pic(book, worn, Rect2(78,116,384,211))
	var helper=Wardrobe.actor(book,u.platform.visual(u.s),u.s.motion)
	helper.add_to_group("catalog_pilot")
	helper.scale=Vector2.ONE*.38
	helper.position=Vector2(-72,218)
	helper.react(u.pending_pose if u.pending_pose=="equip%d"%slot else "inspect%d"%slot)
	photo.rotation_degrees = -3
	if u.s.get("motion",true) and u.pending_pose=="equip%d"%slot:
		photo.scale=Vector2.ONE*.78
		photo.create_tween().tween_property(photo,"scale",Vector2.ONE,.33).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var stamp = _stamp(u, book, Rect2(169, 329, 163, 57))
	var title = _row(u, book, _name(u, worn), Rect2(31, 384, 449, 60), 43, "body", INK, "center")
	var info = _row(u, book, worn.info, Rect2(32, 443, 447, 42), 30, "body", TEAL, "center")
	var desc = u.txt(book, worn.desc, Rect2(34, 490, 443, 75), 29, "thin", BLUE, "center")
	_description(desc,worn.desc,29,75)
	var upgrade = null
	if u.s.act == 2:
		u.btn(book,"Moduły",Rect2(40,564,209,53),u.open_research.bind(slot,u.s.gear[slot]),34,"active")
		if worn.art!="none":
			upgrade = u.btn(book, "Ulepsz sprzęt", Rect2(260,565,207,52), u.go.bind("enchant", slot), 31,"buy")
		else:
			_row(u,book,"Wolne PN  %s"%u.num(u.s.lab.free),Rect2(258,565,210,52),27,"body",TEAL,"center")
	# Tylko podgląd. Zakup i zakładanie nadal wymagają kliknięcia.
	var preview = func(part):
		if not is_instance_valid(photo):return
		photo.choose(part.id)
		if part.id!=worn.id:
			helper.react("inspect4" if part.get("type","")=="wirnik" else "inspect%d"%slot)
		var equipped = part.id == worn.id
		stamp.text = "Założone" if equipped else "Podgląd"
		if is_instance_valid(upgrade):upgrade.visible = equipped
		_fit(title, _name(u, part), 43, 449)
		_fit(info, part.info, 30, 447)
		_description(desc,part.desc,29,75)
	_row(u, book, "Masz   " + u.money(u.s.cash), Rect2(556, 16, 363, 53), 39, "hand", TEAL, "right")
	var stride = 120 if slot == 1 else 160
	var rows=sheets[current].rows
	for i in rows.size():
		var index = rows[i]
		var entry = _catalog_item(u, book, slot, index, 74 + i * stride, stride - 3)
		if items[index].id != worn.id:
			entry.mouse_entered.connect(preview.bind(items[index]))
			entry.mouse_exited.connect(preview.bind(worn))
	if count > 1:
		if current > start:
			u.btn(book, "Wstecz", Rect2(541, 565, 143, 53), _turn_page.bind(u, slot, current - 1), 32, "buy")
		_row(u, book, "%d / %d" % [current-start+1,count], Rect2(692, 565, 148, 53), 32, "body", GREY, "center")
		if current + 1 < start+count:
			u.btn(book, "Dalej", Rect2(845, 565, 143, 53), _turn_page.bind(u, slot, current + 1), 32, "buy")

func _catalog_item(u, book, slot: int, index: int, y: int, height: int) -> Button:
	var item = u.kit[slot][index]
	var worn = u.s.gear[slot] == index
	var owned = item.id in u.s.owned or item.price == 0
	var missing = item.price - u.s.cash
	var status = "Kup za " + u.money(item.price)
	var color = BLUE
	if worn:
		status = "Założone"
		color = TEAL
	elif owned:
		status = "Załóż"
	elif missing > 0:
		status = u.money(item.price) + "  ·  Brakuje " + u.money(missing)
		color = RED
	var locked=Equipment.locked(item,u.progress.omega(u.s),u.s.act)
	if locked:
		status="Odblokuj w sklepie bonusowym"
		color=RED
	var action=u.go.bind("bonus",9) if locked else u.equip.bind(slot,index)
	if u.s.act==2 and not locked and not u.Polar.available(u.s,item):
		action=u.open_research.bind(slot,index)
		var data = u.research.page(u,slot,index)
		status="Zbadaj  •  %d PN"%data.part.cost if data.part.state=="research" else "Zobacz wymagania  ›"
		color=BLUE
	var b = u.btn(book, "", Rect2(529, y, 476, height), action)
	if worn:
		var tick=Node2D.new()
		tick.show_behind_parent=true
		b.add_child(tick)
		tick.draw.connect(func():
			u.Draft.polygon(tick,[3,5,471,1,475,height-8,0,height-5],Color("#55ae8725"))
			tick.draw_line(Vector2(4,12),Vector2(4,height-17),Color("#4f9781"),3,true)
		)
	var icon = u.gear_pic(b, item, Rect2(4, 1, 119, 115) if slot == 1 else Rect2(4, 17, 119, 115))
	if locked or (not owned and missing > 0):
		icon.modulate.a = 0.82
	_row(u, b, _name(u, item), Rect2(128, -1, 347, 40), 30)
	_row(u, b, item.info, Rect2(129, 40, 346, 26), 22, "body", BLUE)
	if slot != 1:
		var detail=u.txt(b, item.desc, Rect2(129, 66, 339, 50), 20, "body", GREY)
		detail.add_theme_constant_override("line_spacing", -4)
		_description(detail,item.desc,20,50)
	if worn:
		u.pic(b, "check", Rect2(127, height - 34, 24, 23))
	var start_x = 158 if worn else 128
	_row(u, b, status, Rect2(start_x, height - 42, 474 - start_x, 40), 30, "hand", color)
	_dash(book, y + height + 1, 536, 1002)
	return b

func _stamp(u, parent, box: Rect2) -> Label:
	var stamp = Control.new()
	stamp.size = box.size
	stamp.position = box.position
	stamp.pivot_offset = box.size / 2
	stamp.rotation_degrees = -6
	stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(stamp)
	var band=ColorRect.new()
	band.size=box.size
	band.color=Color("#ffffee")
	band.mouse_filter=Control.MOUSE_FILTER_IGNORE
	stamp.add_child(band)
	var color = "#33765f"
	var width = box.size.x
	var height = box.size.y
	_ink(stamp, [Vector2(1, 2), Vector2(width - 1, 0), Vector2(width, height), Vector2(0, height - 2), Vector2(1, 0)], 3, color)
	_ink(stamp, [Vector2(3, height - 6), Vector2(width - 4, height - 4), Vector2(width - 5, 5)], 1, "#33765f99")
	var text = _row(u, stamp, "Założone", Rect2(5, 0, width - 10, height), 36, "marker", color, "center")
	if u.s.get("motion", true):
		stamp.scale = Vector2(1.4, 1.4)
		var tween = stamp.create_tween()
		tween.tween_property(stamp, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return text

func _plan(u) -> void:
	var photo = u.paper(Rect2(45, 170, 459, 414), -6.3, "photo", "tape")
	var polar = u.s.act == 2 and not u.duo
	u.pic(photo, "polar" if polar else "running", Rect2(15, 17, 429, 308))
	var shout = ["Sam widziałem.\nOn leci!", "Machaj do nich!", "A gdzie jest\nhamulec?", "Kto ostatni,\nten jajko!"][int(u.s.day - 1) % 4]
	var balloon = Rect2(25, 20, 179, 76)
	if polar:
		shout = "Gdzie mój\nszalik?"
		balloon = Rect2(302, 162, 135, 80)
	var lettering = u.txt(photo, shout, balloon, 29, "marker", "#fffdf9")
	lettering.add_theme_color_override("font_outline_color", Color("#26303b"))
	lettering.add_theme_constant_override("outline_size", 8)
	lettering.rotation_degrees = -2
	var caption = "Kierunek: ciepłe kraje"
	if polar:
		var target = u.target()
		caption = "Wyprawa na Antarktydę" if target.is_empty() else "Polowanie  ·  " + target.name
	elif u.duo:
		caption = "Pojedynek  ·  Gracz %d" % u.duo
	_row(u, photo, caption, Rect2(13, 332, 433, 66), 40, "hand", INK, "center")
	var plan = u.paper(Rect2(525, 66, 674, 466), 2.4, "grid", "clip")
	_row(u, plan, "Plan lotu", Rect2(35, 14, 370, 80), 62, "hand")
	_row(u, plan, "Rekord  %s m" % u.num(u.record()), Rect2(281, 31, 230, 46), 32, "hand", BLUE, "right")
	if u.s.act == 1 and not u.duo:
		_goals(u, plan)
	else:
		_expedition(u, plan)
	_dash(plan, 308, 26, 644)
	for i in range(4):
		var item = u.gear(i)
		var tile=Node2D.new()
		tile.position=Vector2(33+158*i,320)
		plan.add_child(tile)
		tile.draw.connect(func():u.Draft.plate(tile,Rect2(0,0,132,81),Color("#fffbef")))
		u.gear_pic(plan, item, Rect2(37 + 158*i, 319, 124, 84))
		_row(u, plan, _name(u, item), Rect2(19 + 158*i, 402, 157, 41), 27, "hand", INK, "center")
	var day = u.paper(Rect2(1074, 16, 154, 128), 6.0, "plain", "pin")
	_row(u, day, "Dzień", Rect2(3, 21, 148, 39), 31, "hand", INK, "center")
	_row(u, day, str(u.progress.day(u.s)), Rect2(8, 51, 138, 72), 65, "marker", INK, "center")
	var note = u.paper(Rect2(42, 609, 548, 157), 2, "yellow", "tape")
	_row(u, note, "Rada od bociana", Rect2(30, 11, 468, 46), 36, "hand", RED)
	var lesson = []
	if u.gear(1).type == "wirnik":
		lesson = [
			"Śmigło rusza samo po starcie.",
			"D pochyla w przód, A hamuje.",
			"S wyrównuje, spacja włącza dopalacz."
		]
	elif u.duo or (u.s.act == 1 and u.s.cleared == 0 and not _known(u, 0)):
		lesson = [
			"Stuknij A lub D, żeby zmienić kąt lotu.",
			"Przytrzymaj klawisz, żeby zrobić obrót o 360°.",
			"Po obrocie wyrównaj klawiszem S."
		]
	elif polar:
		lesson = [
			"Ruszamy z oazy. Za plażą czeka ocean.",
			"Każda część zdobywa w locie własne PN.",
			"W Badaniach odblokujesz nowy sprzęt."
		]
	if not lesson.is_empty():
		for i in range(lesson.size()):
			_row(u, note, lesson[i], Rect2(30, 53 + i * 31, 490, 31), 25 if polar else 24)
	else:
		var tip = FLIGHT_TIPS[int(u.s.day - 1) % FLIGHT_TIPS.size()]
		if u.s.act == 1 and u.s.cleared < u.foes.size() and _known(u, u.s.cleared):
			tip = "Przed celem obniż lot. Z rozpędu uderzysz mocniej."
		u.txt(note, tip, Rect2(32, 54, 486, 89), 29, "thin", INK)
	var pad = u.paper(Rect2(621, 569, 610, 177), -3)
	_fly(u, pad, Rect2(18, 32, 271, 106), "Start!", u.go.bind("flight"), 65)
	var controls = [["A / D", "kąt lotu"], ["S", "wyrównaj lot"], ["Spacja", "start / ciąg"]]
	for i in range(controls.size()):
		var y = 16 + 51 * i
		_row(u, pad, controls[i][0], Rect2(305, y, 86, 43), 28, "body", BLUE, "center")
		_row(u, pad, controls[i][1], Rect2(414, y, 179, 43), 28)
		_ink(pad, [Vector2(304,y+3),Vector2(395,y+2),Vector2(397,y+42),Vector2(301,y+41),Vector2(304,y+3)], 2.1, BLUE)
	var back = u.btn(u, "Warsztat", Rect2(2, 48, 224, 67), u.go.bind("work"), 39, "back")
	back.rotation_degrees = -5

func _known(u, i: int) -> bool:
	if i<u.s.cleared:return true
	if i!=u.s.cleared or i>=u.foes.size() or u.s.record<=0:return false
	return u.s.record>=u.foes[i].x-Enemies.radar_distance(u.foes[i])

func _goals(u, plan) -> void:
	# Kilometraż jest znany od startu. Nazwa pojawia się po zbliżeniu do celu.
	for i in range(u.foes.size() + 1):
		var label = "Oaza · %s m" % u.num(u.goal())
		var known = i == u.foes.size() or _known(u, i)
		if i < u.foes.size():
			label = u.foes[i].name if known else "?   %s m" % u.num(u.foes[i].x)
		var left = 19 + 159 * (i % 4)
		var top = 96 if i < 4 else 158
		var reached = i < u.s.cleared or u.s.oasis_done
		var current = i == u.s.cleared and not reached
		if current:
			var bg = Polygon2D.new()
			bg.polygon = PackedVector2Array([Vector2(left, top+15), Vector2(left+151, top+7), Vector2(left+155, top+41), Vector2(left+6, top+49)])
			bg.color = Color("#ffde6b9f")
			plan.add_child(bg)
		var tint = TEAL if reached else (RED if current else (INK if known else GREY))
		_row(u, plan, label, Rect2(left+2, top, 153, 55), 30, "hand", tint, "center")
		if reached:
			_ink(plan, [Vector2(left+15, top+33), Vector2(left+145, top+22)], 2.9, "#a33b2fcd")
	_dash(plan, 219, 27, 646)
	var target = u.target()
	if u.s.oasis_done:
		_row(u,plan,"Oaza zdobyta! Leć dalej po rekord.",Rect2(28,228,619,68),36,"hand",TEAL,"center")
	elif target.is_empty():
		_row(u, plan, "Trasa wolna!   Do oazy  %s m" % u.num(u.goal()), Rect2(28, 228, 619, 68), 36, "hand", TEAL, "center")
	elif not _known(u, u.s.cleared):
		var reveal_at = maxi(0,target.x-Enemies.radar_distance(target))
		var aim = "Wzbij się i wypróbuj skrzydła!" if u.s.record <= 0 else "Pobij swój rekord  ·  %s m" % u.num(u.s.record)
		var tip = "Po wybiciu zerknij na portret u dołu ekranu."
		if u.s.record > 0:
			tip = "Odkrycie przy %s m   ·   Brakuje %s m" % [u.num(reveal_at), u.num(ceili(reveal_at - u.s.record))]
		_row(u, plan, aim, Rect2(26, 220, 622, 47), 36, "hand", TEAL, "center")
		_row(u, plan, tip, Rect2(26, 266, 622, 36), 25, "body", BLUE, "center")
	else:
		_target_stats(u, plan, target)

func _target_stats(u, page, target) -> void:
	u.pic(page, "foe%d"%target.get("art_id",target.index), Rect2(20, 229, 52, 61))
	_row(u, page, target.name, Rect2(77, 222, 132, 76), 27, "hand", RED, "center")
	var captions = ["Dystans", "Wysokość", "Siła uderzenia"]
	var values = [u.num(target.x) + " m", u.num(target.h) + " m", u.num(target.power)]
	for j in range(3):
		var x = 206 + 147*j
		_row(u, page, captions[j], Rect2(x, 227, 145, 29), 22, "body", GREY, "center")
		_row(u, page, values[j], Rect2(x, 255, 145, 43), 33, "marker", BLUE, "center")

func _expedition(u, page) -> void:
	var target = u.target()
	if u.duo:
		u.pic(page, "route", Rect2(30, 98, 605, 113))
		var goal = "Leć jak najdalej!" if u.duo == 1 else ("Do pobicia   %s m" % u.num(u.first.distance))
		_row(u, page, goal, Rect2(31, 222, 606, 75), 45, "hand", RED, "center")
		return
	_polar_route(u, page, target)
	_dash(page, 215, 26, 644)
	if not target.is_empty():
		_target_stats(u, page, target)
		return
	var labels = ["Ocean", "Kry lodowe", "Biegun" if not u.s.finished else "Po finale"]
	var values = [u.num(World.SOUTH_SEA)+" m", u.num(World.ICE_SHORE)+" m", u.num(u.goal())+" m" if not u.s.finished else "Wolny lot"]
	for i in range(labels.size()):
		var x = 26 + i * 206
		_row(u, page, labels[i], Rect2(x, 227, 206, 29), 22, "body", GREY, "center")
		_row(u, page, values[i], Rect2(x, 255, 206, 43), 33, "marker", BLUE, "center")

# Wyprawa ma własną skalę. Polowanie kończy się w krainie wybranego morsa.
func _polar_route(u, page, target) -> void:
	var stops = ["Oaza"] + World.SOUTH_NAMES
	var stamps = [4,5,0,1,6,3]
	if not target.is_empty():
		stops.resize(3+u.s.boss_id)
	var centers = []
	for k in stops.size():centers.append(70+roundi(535.0*k/(stops.size()-1)))
	var sketch = Node2D.new()
	page.add_child(sketch)
	sketch.draw.connect(func():
		for i in range(stops.size()):
			var x = centers[i]
			sketch.draw_set_transform(Vector2(x, 138))
			if i + 1 < stops.size():
				var end = centers[i+1] - x - 34
				sketch.draw_dashed_line(Vector2(33, 0), Vector2(end, 0), Color(BLUE), 2.5, 5, true, true)
				u.Draft.polygon(sketch, [end-6,-5, end+2,0, end-6,5], Color(BLUE))
			_route_stamp(u.Draft, sketch, stamps[i])
		sketch.draw_set_transform(Vector2.ZERO)
	)
	for i in range(stops.size()):
		var width = 104
		var color = RED if i == stops.size()-1 else BLUE
		_row(u, page, stops[i], Rect2(centers[i] - width * 0.5, 170, width, 36), 23, "body", color, "center")

func _route_stamp(draft, c, i: int) -> void:
	var edge = Color("#283c48")
	var sky = ["#80c5df", "#c5e1ed", "#a9e5ff", "#b9dbe6", "#ffebad", "#97d4ee", "#b4d7ff"]
	c.draw_circle(Vector2(1, 3), 29, Color("#24334735"), true, -1, true)
	c.draw_circle(Vector2.ZERO, 29, Color("#fff9dd"), true, -1, true)
	c.draw_circle(Vector2.ZERO, 29, edge, false, 2.4, true)
	c.draw_circle(Vector2.ZERO, 25, Color(sky[i]), true, -1, true)
	match i:
		0:
			for a in [Vector2(-7,6), Vector2(9,-10)]:
				var x=a.x
				var y=a.y
				draft.polygon(c,[x-13,y,x-5,y-7,x+9,y-5,x+13,y+1,x+6,y+8,x-9,y+7],Color("#89d8ee"),edge,2)
				draft.polygon(c,[x-13,y,x-5,y-7,x+9,y-5,x+13,y+1,x+4,y+3,x-8,y+3],Color.WHITE,edge,1)
		1:
			draft.polygon(c,[-21,9,-14,-13,-6,-10,-1,8,7,-11,15,-18,22,10],Color("#4c7b91"),edge,2)
			draft.polygon(c,[-21,7,-10,5,9,7,21,6,14,16,-13,15],Color("#2687b4"),edge,2)
			c.draw_line(Vector2(-4,10),Vector2(12,10),Color.WHITE,2,true)
		3:
			draft.polygon(c,[-19,11,0,7,20,11,9,17,-12,16],Color.WHITE,edge,2)
			c.draw_line(Vector2(-6,13),Vector2(-6,-19),edge,3,true)
			draft.polygon(c,[-6,-18,17,-12,-6,-4],Color("#f6513d"),edge,2)
		4:
			draft.polygon(c, [-18,13, -8,8, 7,7, 18,13, 11,17, -11,17], Color("#5dc8dc"), edge, 2)
			draft.polygon(c, [-5,11, -2,-1, 5,-10, 4,-2, 1,11], Color("#ce8050"), edge, 2)
			draft.polygon(c, [4,-8, -16,-5, -12,-11, -4,-14, 4,-10, 13,-15, 20,-8, 12,-9, 18,-4, 17,2], Color("#64bc4d"), edge, 2)
		5:
			draft.polygon(c, [-22,7, -13,5, -4,-10, 6,-16, 15,-13, 20,-6, 12,-7, 7,-1, 13,6, 21,7, 12,15, -12,15], Color("#269ccd"), edge, 2)
			draft.polygon(c, [-10,4, -2,-9, 6,-13, 13,-11, 6,-8, 1,-3, -1,4, -4,1], Color.WHITE)
			c.draw_line(Vector2(-7,10), Vector2(9,10), Color("#80e7ee"), 3, true)
		6:
			draft.polygon(c, [-20,12, -7,-16, 2,0, 10,-9, 21,12], Color.WHITE, edge, 2.4)
			draft.polygon(c, [-7,-11, -8,10, 15,10, 10,-5, 2,4], Color("#65b5ee"))
			c.draw_line(Vector2(-13,16), Vector2(12,16), Color("#3988b3"), 3, true)

func finish_pose(result:Dictionary) -> String:
	if result.get("won",false) or result.get("new_record",false) or result.get("boss",false):return "win"
	return "land" if result.get("soft",false) else "crash"

func _results(u) -> void:
	var r = u.result
	var duel = bool(u.duo)
	var mode=r.get("mode","")
	var arcade=mode=="arcade"
	var series=mode=="series"
	var page = u.paper(Rect2(163, 53, 954, 706), -1.6, "plain", "tape")
	var title = "Pojedynek" if duel else "Dzień %d" % r.day
	if arcade:title="Arcade"
	if series:title="Seria ×%d"%r.combo
	var verdict = "Nowy rekord!" if r.new_record else "Po locie!"
	if duel:
		if is_equal_approx(float(r.distance), float(u.first.distance)):
			verdict = "Remis!"
		else:
			verdict = "Wygrywa gracz %d!" % (1 if u.first.distance > r.distance else 2)
	elif r.won:
		verdict = "Na miejscu!"
	_row(u, page, title, Rect2(48, 34, 329, 112), 80, "marker", BLUE)
	var award = _row(u, page, verdict, Rect2(390, 73, 260, 53), 39, "hand", RED, "center")
	award.rotation_degrees = -5
	if u.s.get("motion",true):
		var mood=finish_pose(r)
		if duel:mood="win" if r.distance>u.first.distance else "land"
		ResultPilot.new().play(page,r,mood,u.platform.visual(u.s))
		award.pivot_offset=award.size*.5
		award.scale=Vector2.ONE*.72
		award.create_tween().tween_property(award,"scale",Vector2.ONE,.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		u.pic(page, "bird0" if r.won else ("bird5" if r.new_record else "bird11"), Rect2(654, 32, 247, 118))
	_row(u, page, "Próba lotu", Rect2(69, 150, 282, 44), 33, "hand")
	_row(u, page, "Gracz 2" if duel else "Wynik", Rect2(354, 150, 237, 44), 33, "hand", INK, "right")
	_row(u, page, "Gracz 1" if duel else ("Punkty" if arcade else ("Seria" if series else "Zarobek")), Rect2(602, 150, 281, 44), 33, "hand", INK, "right")
	_ink(page, [Vector2(52,199),Vector2(902,199)], 1.1, "#343a4260")
	for i in range(4):
		var y = 201 + i*60
		var amount = float(r[STATS[i]])
		var limit = maxf(1, amount)
		if duel:
			limit = maxf(limit, u.first[STATS[i]])
		else:
			limit = maxf(limit, u.s.best[i])
		var meter = ColorRect.new()
		meter.color = Color(PAINTS[i])
		meter.position = Vector2(53, y)
		meter.size = Vector2(847.0 * clampf(amount / limit, 0, 1), 57)
		meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
		page.add_child(meter)
		if u.s.get("motion", true):
			meter.scale.x = 0.001
			var fill = meter.create_tween()
			fill.tween_interval(0.10 * i)
			fill.tween_property(meter, "scale:x", 1.0, 0.50).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		var in_water = r.depth>0 or (duel and u.first.depth>0)
		_row(u, page, "Lot + woda" if i==2 and in_water else CATEGORIES[i], Rect2(68, y, 246, 57), 32)
		_row(u, page, _result_text(u, r, i), Rect2(319, y, 272, 57), 33, "body", INK, "right")
		var other = _result_text(u, u.first, i) if duel else "+" + u.money(r.pays[i])
		if arcade:other="+"+u.num(r.pays[i])+" pkt"
		if series:other=["Trafienia  ×%d"%r.combo,"Obroty  ×%d"%r.spins,"Odbicia  ×%d"%r.skips,"Siła  %d"%r.impact][i]
		_row(u, page, other, Rect2(609, y, 274, 57), 35, "hand", INK, "right")
		_ink(page, [Vector2(52,y+58),Vector2(902,y+58)], 1.1, "#343a4252")
	if duel:
		var gap = absf(float(r.distance) - float(u.first.distance))
		_row(u, page, "Różnica    %s m" % u.num(gap), Rect2(67, 444, 816, 65), 42, "hand", TEAL)
	else:
		var gain = "+%s EXP" % u.num(r.xp) if not mode else ("Klasyczny" if mode=="classic" else "")
		if r.bp > 0:
			gain += ("   ·   " if gain else "")+"+%s PB" % u.num(r.bp)
		if r.has("pn"):
			gain+="  •  +%d PN na część  •  +%d wolnych"%[r.pn,r.free_pn]
		if r.get("challenge_cash",0)>0 and not r.has("pn"):
			gain+="   +"+u.money(r.challenge_cash)+" z wyzwań"
		_row(u, page, gain, Rect2(68, 441, 395, 62), 39, "hand", TEAL)
		_row(u, page, "Razem    %s" % ((u.num(r.cash)+" pkt") if arcade else u.money(r.cash)), Rect2(466, 441, 417, 62), 42, "hand", TEAL, "right")
	var n=r.get("unlocks",[]).size()
	if n:
		var b=u.btn(page,"",Rect2(51,499,844,37),_rewards.bind(u),26,"buy")
		var sample="   •   ".join(r.unlocks.slice(0,2))
		if n>2:sample+="   +%d"%(n-2)
		_row(u,b,"Zdobyte    "+sample+"     ›",Rect2(14,0,815,37),26,"body",TEAL,"center")
		_row(u,page,r.message,Rect2(48,538,853,39),23,"body",BLUE,"center")
	else:
		u.txt(page,r.message,Rect2(49,501,849,71),25,"body",BLUE,"center")
	if r.spins>0 and not series:
		_row(u,page,"Obroty  ×%d"%r.spins,Rect2(398,28,246,41),28,"body",BLUE,"center")
	if r.won and not duel:
		_fly(u, page, Rect2(327, 579, 302, 98), "Dalej!", u.after_results, 56)
	else:
		u.btn(page, "Tryby" if series else ("Zestaw" if mode else "Warsztat"), Rect2(52, 589, 260, 83), u.after_results, 43)
		_ink(page, [Vector2(94,631),Vector2(55,632),Vector2(65,622),Vector2(55,632),Vector2(66,641)], 2.7)
		if r.has("pn"):
			u.btn(page,"Badania",Rect2(324,594,186,74),u.open_tree.bind(1,u.s.gear[1]),34,"active")
		_fly(u, page, Rect2(531, 579, 368, 97), "Rewanż!" if duel else "Jeszcze raz!", u.retry, 54)

func _rewards(u):
	u.go("prizes")

func prizes(u):
	var r=u.result
	var p=u.paper(Rect2(163,55,954,692),-1.6,"plain","pin")
	_row(u,p,"Zdobyte w tym locie",Rect2(48,30,671,79),59,"hand",BLUE)
	u.btn(p,"Wyniki",Rect2(761,36,201,65),u.go.bind("results"),38,"back")
	var first=u.arg_now*16
	for i in range(first,mini(first+16,r.unlocks.size())):
		var j=i-first
		var x=44+(j%2)*445
		var y=129+floori(j/2.0)*55
		u.pic(p,"check",Rect2(x,y+7,36,36))
		_row(u,p,r.unlocks[i],Rect2(x+52,y,362,49),32,"hand",INK)
	_dash(p,574,45,911)
	_row(u,p,"Wyzwania   +%s     •     Zdobyte PB   +%d"%[u.money(r.challenge_cash),r.bp],Rect2(49,597,619,60),32,"body",TEAL)
	if first>0:u.btn(p,"‹",Rect2(690,601,88,58),u.go.bind("prizes",u.arg_now-1),40,"tab")
	if first+16<r.unlocks.size():u.btn(p,"›",Rect2(804,601,88,58),u.go.bind("prizes",u.arg_now+1),40,"buy")

func _result_text(u, result, i):
	if STATS[i] == "duration":
		var air = snappedf(result.airborne, 0.1)
		var roll = snappedf(maxf(0.0, result.duration - air), 0.1)
		return ("%.1f + %.1f s" % [air, roll]).replace(".", ",")
	return u.num(result[STATS[i]]) + UNITS[i]
