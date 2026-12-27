extends Panel

## Lista modeli obok maszyny. Najechanie przymierza część, a jeden przycisk
## kupuje ją i od razu zakłada. Paski pokazują różnicę do obecnej części.
const UI = preload("res://ui/FarmUI.gd")
const Workshop = preload("res://ui/Workshop.gd")
const Equipment = preload("res://progression/Equipment.gd")
const TITLES = ["Pojazdy","Skrzydła","Dopalacze","Gadżety"]
const ROW = 104.
# Pole, które opisuje pasek, i wartość równa pełnemu paskowi.
const BARS = [
	[["launch",88.],["kick",54.]],
	[["glide",67.],["cap",365.]],
	[["thrust",57.],["capacity",18.]],
	[]
]
var u
var slot := 0
var chosen := -1
var rows := {}
var preview: Callable
var list: ScrollContainer

func open(game, index: int, fitting: Callable) -> void:
	u = game
	slot = index
	preview = fitting
	name = "PartPanel"
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel",UI.plate(UI.PAPER,18))
	var head = UI.panel(self,Rect2(5,5,size.x-10,72),UI.ORANGE,12,0,0)
	UI.label(u,head,TITLES[slot],Rect2(20,0,300,72),45,UI.INK,"marker","left")
	var x = 330.
	if slot in [1,3]:
		for g in (Workshop.WING_GROUPS if slot==1 else Equipment.GROUPS).size():
			var word = (Workshop.WING_GROUPS if slot==1 else Equipment.GROUPS)[g]
			var w = 40+u.fonts.body.get_string_size(tr(word),HORIZONTAL_ALIGNMENT_LEFT,-1,23).x*.93
			if slot==3:x = maxf(196.,x if g else 0.)
			var chip = UI.button(u,head,Rect2(x if slot==3 else x-60,13,w,46),_jump.bind(g),word,23,Color("#fff1d2"))
			chip.name = "Group%d"%g
			chip.set_meta("nav_skip",true)
			x += w+7
	var close = UI.button(u,head,Rect2(size.x-72,11,51,50),u.go.bind("work"),"×",38)
	close.accessibility_name = "Zamknij"
	close.set_meta("nav_skip",true)
	list = ScrollContainer.new()
	list.position = Vector2(12,84)
	list.size = Vector2(size.x-20,size.y-97)
	list.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(list)
	var box = Control.new()
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	list.add_child(box)
	var y = 4.
	for i in Workshop.order(u.kit[slot],slot):
		_row(box,i,y)
		y += ROW+7
	box.custom_minimum_size = Vector2(size.x-38,y)
	chosen = u.s.gear[slot]
	rows[chosen].set_meta("nav_start",true)
	_paint_choice()
	_reveal.call_deferred(chosen)

func _reveal(i: int) -> void:
	if not is_inside_tree():return
	await get_tree().process_frame
	if is_instance_valid(list) and rows.has(i):
		var goal = rows[i].position.y-ROW-7
		list.scroll_vertical = maxi(0,int(goal))

func _jump(g: int) -> void:
	for i in Workshop.order(u.kit[slot],slot):
		if Workshop.group(slot,u.kit[slot][i])==g:
			list.scroll_vertical = int(rows[i].position.y)-4
			pick(i)
			return

func _state(i: int) -> String:
	var item = u.kit[slot][i]
	if u.s.gear[slot]==i:return "worn"
	if Equipment.locked(item,u.progress.omega(u.s),u.s.act):return "locked"
	if item.id in u.s.owned or item.price==0:return "owned"
	return "buy" if item.price<=u.s.cash else "poor"

func _act(i: int) -> void:
	match _state(i):
		"worn":u.note("Ta część jest już założona.")
		"locked":u.go("shop",9)
		_:u.equip(slot,i)

func pick(i: int) -> void:
	if chosen==i:return
	chosen = i
	_paint_choice()
	preview.call(u.kit[slot][i].id if u.s.gear[slot]!=i else "")

func _paint_choice() -> void:
	for i in rows:
		var on = i==chosen
		var fill = Color("#ffe58b") if on else Color("#c9f3dd") if u.s.gear[slot]==i else UI.SAND
		var p = UI.plate(fill,13,5 if on else 0,0)
		for key in ["normal","hover","pressed"]:rows[i].add_theme_stylebox_override(key,p)

func _row(root, i: int, y: float) -> void:
	var item = u.kit[slot][i]
	var state = _state(i)
	var width = size.x-42
	var b = Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.position = Vector2(4,y)
	b.size = Vector2(width,ROW)
	b.name = "Model%d"%i
	b.accessibility_name = item.name
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.add_theme_stylebox_override("focus",StyleBoxEmpty.new())
	b.pressed.connect(pick.bind(i))
	b.mouse_entered.connect(pick.bind(i))
	b.set_meta("pick",pick.bind(i))
	b.set_meta("accept",_act.bind(i))
	root.add_child(b)
	rows[i] = b
	var icon = u.gear_pic(b,item,Rect2(9,9,104,86))
	if state in ["locked","poor"]:icon.modulate.a = .8
	var right = 210.
	var room = width-126-right-14
	var title = UI.label(u,b,item.name,Rect2(124,3,room,40),30,UI.INK,"body","left")
	title.name = "Title"
	var words = item.info.replace("Impuls  ·  ","").split("  ·  ")
	if BARS[slot].is_empty():
		UI.label(u,b,item.info,Rect2(124,38,room,28),22,UI.TEAL,"body","left")
		var l = UI.text_block(u,b,item.desc,Rect2(127,62,room-6,38),18,UI.GREY,"left")
		l.add_theme_constant_override("line_spacing",-4)
	else:
		var worn = u.gear(slot)
		for k in 2:
			var bar = BARS[slot][k]
			var left = 126+k*(room*.5)
			var now = float(worn.get(bar[0],0))/bar[1]
			var value = float(item.get(bar[0],0))/bar[1]
			# Zielony to część wspólna. Żółty pokazuje zysk, czerwony stratę.
			UI.meter(b,Rect2(left,46,room*.5-15,17),value if state=="worn" else now,UI.GREEN,0. if state=="worn" else maxf(value,.0001))
		var notes = _notes(item,words)
		for k in 2:UI.label(u,b,notes[k],Rect2(123+k*(room*.5),67,room*.5-4,29),21,UI.TEAL,"body","left")
	var spot = Rect2(width-right-8,22,right,60)
	match state:
		"worn":
			UI.tick(b,Vector2(spot.position.x+18,42),22)
			UI.label(u,b,"Założone",Rect2(spot.position.x+46,20,right-50,60),29,UI.TEAL)
		"locked":
			_button(b,spot,"Odblokuj w Sklepie",i,23,UI.PAPER)
		"owned":
			_button(b,spot,"Zdejmij" if item.id in ["none_load","none_boost"] else "Załóż",i,30,UI.LIGHT)
		"buy":
			_button(b,spot,"Kup "+u.money(item.price),i,30,UI.BUY)
		"poor":
			UI.label(u,b,u.money(item.price),Rect2(spot.position.x,12,right,42),29,UI.INK)
			UI.label(u,b,"Brakuje "+u.money(item.price-u.s.cash),Rect2(spot.position.x,50,right,36),22,UI.WARN)

func _button(b, spot: Rect2, word: String, i: int, px: int, fill: Color) -> void:
	var go = UI.button(u,b,spot,_act.bind(i),word,px,fill)
	go.name = "Act"
	go.set_meta("nav_skip",true)
	go.mouse_entered.connect(pick.bind(i))

func _notes(item: Dictionary, words: PackedStringArray) -> Array:
	match slot:
		0:return ["Rozpęd "+words[0],"Wybicie %s +%d"%[u.controls.caption(4),item.kick] if item.kick>0 else "Rusza samo"]
		1:return [words[0].replace("+","Lot +") if item.type!="wirnik" else words[0],"Limit"+words[1].trim_prefix("limit")]
	if item.type=="brak":return ["Bez ciągu","Bez paliwa"]
	if item.type=="impuls":return ["Ciąg +%d km/h"%item.thrust,"Impulsy  ×%d"%item.capacity]
	return ["Ciąg +%d/s"%item.thrust,("Paliwo %s s"%String.num(item.capacity,1)).replace(".",",")]
