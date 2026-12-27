extends Control

## Stała rama menu. Zakładki, portfel, podzakładki, podpowiedzi i strzałka startu
## mają na każdym ekranie to samo miejsce. Strona dostaje pole 1600 × 900 pod paskiem.
const UI = preload("res://ui/FarmUI.gd")
const BarnArt = preload("res://ui/BarnArt.gd")
const Route = preload("res://ui/Route.gd")
const TABS = [["Warsztat","work"],["Wyprawa","expeditions"],["Ekwipunek","locker"],["Sklep","shop"],["Pilot","player"]]
const BAR = 84.
const SUB_Y = 104.
# Nazwa czynności, klawiatura, pad.
const KEYS = {
	"tabs":["1–5","LB RB"], "sub":["Q E","LT RT"], "accept":["Enter","A"], "alt":["R","X"],
	"fly":["Spacja","Y"], "back":["Esc","B"], "team":["Tab","View"], "help":["F1",""], "search":["F",""],
	"move":["move","move"], "updown":["updown","updown"], "side":["side","side"]
}
var u
var section := -1
var guest := false # Ekipa otwarta z ekranu tytułowego bez wczytanego zapisu.
var tabs: Array[Button] = []
var subs := []
var sub_index := 0
var launch: Button
var money: Label
var points: Label
var _hints := []
var _strip: Control
var _box_spot := Vector2.ZERO
var _box_badge: Panel
var _chrome: Control
var _subbar: Control

func setup(game, tab: int, backdrop := true, arrow := true, visitor := false) -> void:
	u = game
	guest = visitor
	section = tab
	if backdrop:scenery(u,self)
	_chrome = _layer()
	_chrome.z_index = 12
	if not guest:_top()
	_strip = _layer()
	_strip.draw.connect(_draw_hints)
	if arrow:_arrow()

# Przyciemniony warsztat pod panelami. Używają go też ekrany bez paska.
static func scenery(game, root: Control) -> void:
	var barn = BarnArt.new()
	barn.size = root.size
	barn.still = true
	root.add_child(barn)
	barn.setup(game)
	var shade = ColorRect.new()
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.size = root.size
	shade.color = Color("#08253bc2") if game.s.act==2 else Color("#2c1026b8")
	root.add_child(shade)

func _layer() -> Control:
	var c = Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.size = size
	add_child(c)
	return c

func place(page: Control) -> void:
	page.size = size
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(page)
	move_child(page,_chrome.get_index())

func _ink() -> Color:
	return Color("#0e3047") if u.s.act==2 else Color("#381a30")

func _top() -> void:
	var tint = _ink()
	_chrome.draw.connect(func():
		_chrome.draw_rect(Rect2(0,0,1600,BAR),tint)
		_chrome.draw_rect(Rect2(0,BAR-4,1600,4),UI.INK)
		_chrome.draw_rect(Rect2(0,BAR,1600,5),Color("#160d2255"))
	)
	var x = 20.
	for i in TABS.size():
		var word: String = tr(TABS[i][0])
		var w = u.fonts.body.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,33).x+80
		var active = i==section
		var b = UI.button(u,_chrome,Rect2(x,10,w,61),open_tab.bind(i),"",33,UI.HONEY if active else Color.TRANSPARENT)
		b.name = "Tab%d"%i
		b.accessibility_name = TABS[i][0]
		var ink = UI.INK if active else UI.PAPER
		b.draw.connect(func():
			if not active and b.is_hovered():b.draw_style_box(UI.plate(Color("#ffffff1f"),12,0,0),Rect2(0,0,w,61))
			UI.keycap(b,u.fonts.body,Vector2(14,16),str(i+1),ink,29.)
		)
		b.mouse_entered.connect(b.queue_redraw)
		b.mouse_exited.connect(b.queue_redraw)
		UI.label(u,b,TABS[i][0],Rect2(47,-1,w-54,61),33,ink)
		tabs.append(b)
		if i==2:_box_spot = Vector2(x+w-3,19)
		if i==4 and u.meta.unspent_points(u)+(u.Acts.stars(u.s) if u.s.oasis_done else 0)>0:badge(_chrome,Vector2(x+w-3,19),u.meta.unspent_points(u)+(u.Acts.stars(u.s) if u.s.oasis_done else 0))
		x += w+9
	var cog = UI.button(u,_chrome,Rect2(1526,13,56,56),u.go.bind("settings"),"",30,Color.TRANSPARENT)
	cog.name = "Settings"
	cog.accessibility_name = "Ustawienia"
	cog.tooltip_text = "Ustawienia   •   F10"
	cog.draw.connect(_cog.bind(cog))
	cog.mouse_entered.connect(cog.queue_redraw)
	cog.mouse_exited.connect(cog.queue_redraw)
	var crew = UI.button(u,_chrome,Rect2(1364,13,144,54),u.toggle_team,"",32,Color("#97e6ba"))
	crew.name = "Crew"
	crew.accessibility_name = "Ekipa"
	crew.draw.connect(func():UI.keycap(crew,u.fonts.body,Vector2(11,13),"Tab" if not u.nav.pad else "View",UI.INK,27.))
	UI.label(u,crew,"Ekipa",Rect2(60,-2,79,54),31)
	var purse = Control.new()
	purse.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chrome.add_child(purse)
	money = UI.label(u,purse,"",Rect2(1176,8,176,64),40,UI.HONEY,"marker","right")
	points = UI.label(u,purse,"",Rect2(1000,8,150,64),36,UI.BUY,"marker","right")
	purse.draw.connect(func():
		var width = money.get_theme_font("font").get_string_size(money.text,HORIZONTAL_ALIGNMENT_LEFT,-1,money.get_theme_font_size("font_size")).x
		var p = Vector2(1326-width,41)
		for ring in [[15,UI.INK],[12,Color("#ffe257")],[9,Color("#cb6b12")],[7,Color("#ffb51c")]]:
			purse.draw_circle(p,ring[0],ring[1],true,-1,true)
	)
	wallet()
	refresh_boxes()

func refresh_boxes() -> void:
	if guest:return
	if is_instance_valid(_box_badge):_box_badge.free()
	if u.s.chests>0:_box_badge = badge(_chrome,_box_spot,u.s.chests)

func wallet(amount := -1) -> void:
	if guest:return
	money.text = u.money(u.s.cash if amount<0 else amount)
	points.text = u.num(u.s.lab.free)+" PN" if u.s.act==2 else ""
	money.get_parent().queue_redraw()

func badge(root, at: Vector2, n: int) -> Panel:
	var w = 27. if n<10 else 37.
	var p = UI.panel(root,Rect2(at.x-w*.5,at.y-15,w,27),UI.RED,13,0,0)
	UI.label(u,p,str(mini(n,99)),Rect2(-3,-1,w+6,27),20,UI.LIGHT)
	return p

func _cog(b) -> void:
	b.draw_circle(Vector2(28,28),27,UI.INK,true,-1,true)
	b.draw_circle(Vector2(28,28),23.5,UI.HONEY if b.is_hovered() else UI.PAPER,true,-1,true)
	var points_ring = PackedVector2Array()
	for i in 8:
		for pair in [[-.36,11.5],[-.23,11.5],[-.16,15.5],[.16,15.5],[.23,11.5]]:
			points_ring.append(Vector2(28,28)+Vector2.from_angle(i*PI/4+pair[0])*pair[1])
	points_ring.append(points_ring[0])
	b.draw_polyline(points_ring,UI.INK,3,true)
	b.draw_circle(Vector2(28,28),5,UI.INK,false,3,true)

func open_tab(i: int) -> void:
	if i<0 or i>=TABS.size():return
	# Aktywna zakładka wraca na swój pierwszy widok.
	u.go(TABS[i][1])

# Każdy wpis to napis i czynność. Q oraz E przechodzą między sąsiednimi.
func subtabs(items: Array, current: int) -> void:
	subs = items
	sub_index = current
	if is_instance_valid(_subbar):
		remove_child(_subbar)
		_subbar.queue_free()
	_subbar = _layer()
	move_child(_subbar,_chrome.get_index())
	var x = 28.
	for i in items.size():
		var w = u.fonts.body.get_string_size(tr(items[i][0]),HORIZONTAL_ALIGNMENT_LEFT,-1,31).x+58
		var b = UI.button(u,_subbar,Rect2(x,SUB_Y,w,54),items[i][1],items[i][0],31,UI.HONEY if i==current else UI.PAPER)
		b.name = "Sub%d"%i
		if items[i].size()>2 and items[i][2]>0:badge(_subbar,Vector2(x+w-6,SUB_Y+6),items[i][2])
		x += w+16
	var caps = x+6
	_subbar.draw.connect(func():
		var keys = ["LT","RT"] if u.nav.pad else ["Q","E"]
		var step = UI.keycap(_subbar,u.fonts.body,Vector2(caps,SUB_Y+12),keys[0])
		UI.keycap(_subbar,u.fonts.body,Vector2(caps+step+10,SUB_Y+12),keys[1])
	)

func step_sub(n: int) -> void:
	if subs.is_empty():return
	subs[posmod(sub_index+n,subs.size())][1].call()

func hints(rows: Array) -> void:
	_hints = rows
	_strip.queue_redraw()

func device_changed() -> void:
	_strip.queue_redraw()
	if is_instance_valid(_subbar):_subbar.queue_redraw()
	if not guest:_chrome.get_node("Crew").queue_redraw()

func _draw_hints() -> void:
	if _hints.is_empty():return
	var font: Font = u.fonts.body
	var col = 1 if u.nav.pad else 0
	var rows = _hints.filter(func(row):return KEYS[row[0]][col]!="")
	var total = 34.
	for row in rows:
		total += font.get_string_size(tr(row[1]),HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+32+_cap_width(font,KEYS[row[0]][col])
	var plate = UI.plate(Color(_ink(),.86),14,0,0)
	plate.corner_radius_bottom_left = 0
	plate.corner_radius_bottom_right = 0
	_strip.draw_style_box(plate,Rect2(18,853,total-12,47))
	var x = 37.
	for row in rows:
		x += UI.keycap(_strip,font,Vector2(x,863),KEYS[row[0]][col],UI.LIGHT,28.)+9
		var word = tr(row[1])
		_strip.draw_string(font,Vector2(x,885),word,HORIZONTAL_ALIGNMENT_LEFT,-1,22,UI.LIGHT)
		x += font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+23

static func _cap_width(font: Font, value: String) -> float:
	match value:
		"move":return 70.
		"updown","side":return 40.6
	return maxf(28.,font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+15.4)

func _arrow() -> void:
	launch = arrow(u,self,"LECIMY!","",u.start)
	refresh_goal()

func refresh_goal() -> void:
	if not is_instance_valid(launch):return
	var goal = Route.goal(u)
	launch.get_node("Goal").text = "%s  ·  %s m"%[goal.name,u.num(goal.x)]

static func arrow(game, root, title: String, detail: String, action: Callable) -> Button:
	var b = UI.button(game,root,Rect2(1200,757,386,130),action,"",60,Color.TRANSPARENT)
	b.name = "Launch"
	b.accessibility_name = title
	b.draw.connect(func():
		var a = PackedVector2Array([Vector2(3,23),Vector2(286,23),Vector2(286,3),Vector2(383,65),Vector2(286,127),Vector2(286,107),Vector2(3,107),Vector2(20,65),Vector2(3,23)])
		b.draw_polyline(a,Color("#2b142899"),14,true)
		b.draw_colored_polygon(a,Color("#ff5a30") if b.is_hovered() else UI.RED)
		b.draw_polyline(a,UI.INK,7,true)
		b.draw_line(Vector2(17,31),Vector2(291,31),Color("#ff9770"),4,true)
		b.draw_line(Vector2(18,99),Vector2(291,99),Color("#c52330"),5,true)
	)
	b.mouse_entered.connect(b.queue_redraw)
	b.mouse_exited.connect(b.queue_redraw)
	UI.label(game,b,title,Rect2(24,18,290,62),57,UI.LIGHT,"marker")
	var line = UI.label(game,b,detail,Rect2(24,70,290,35),23,UI.LIGHT)
	line.name = "Goal"
	return b
