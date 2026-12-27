extends "res://ui/ResearchStyle.gd"

## Drzewko jednej kategorii. Położenie kart wynika z rzeczywistych warunków
## odblokowania, a dłuższe gałęzie przewijają się za kursorem.
const TOP = 168.
const COLUMN = 194.
var lanes = {}
var rows := 0
var tiers := 0
var step := COLUMN
var boxes = {}
var cards = {}
var numbers = {}
var active := -1
var route = []
var list: ScrollContainer
var board: Control
var foot: Control

func setup(game, category: int) -> void:
	setup_cards(game,category)
	name = "ResearchTree"
	_lane(0)
	var total = 0
	for entry in data:
		tiers = maxi(tiers,entry.tier)
		if entry.owned:total += 1
	line(self,"Modele  %d / %d"%[total,parts.size()],Rect2(1180,106,392,50),29,UI.BUY,"right")
	if slot>=2 and u.s.gear[slot]!=0:
		var off = UI.button(u,self,Rect2(1010,104,190,54),u.equip.bind(slot,0),"Zdejmij",28,UI.PAPER)
		off.name = "Remove"
	list = ScrollContainer.new()
	list.position = Vector2(20,TOP)
	list.size = Vector2(1560,582)
	list.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(list)
	board = Control.new()
	board.mouse_filter = Control.MOUSE_FILTER_PASS
	step = maxf(COLUMN,1556./tiers)
	board.custom_minimum_size = Vector2(step*tiers,580)
	list.add_child(board)
	list.gui_input.connect(_wheel)
	_board()
	active = u.study_index
	if tiers*COLUMN>1560:
		var arrows = [_side(Rect2(22,430,46,72),"‹",-1),_side(Rect2(1532,430,46,72),"›",1)]
		var bar = list.get_h_scroll_bar()
		var update = func():
			arrows[0].visible = bar.value>8
			arrows[1].visible = bar.value<bar.max_value-bar.page-8
		bar.value_changed.connect(func(_v):update.call())
		bar.changed.connect(update)
	_select(active)
	_centre.call_deferred()
	u.shell.hints([["move","model"],["accept","zbadaj / kup / załóż"],["alt","modyfikacje"],["sub","kategoria"],["back","warsztat"],["fly","leć"]])

func _side(box: Rect2, word: String, n: int) -> Button:
	var b = UI.button(u,self,box,func():list.scroll_horizontal += int(n*step*3),word,40,UI.PAPER)
	b.set_meta("nav_skip",true)
	return b

func _wheel(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP:list.scroll_horizontal -= int(step*.6)
		elif e.button_index==MOUSE_BUTTON_WHEEL_DOWN:list.scroll_horizontal += int(step*.6)

func _centre() -> void:
	if not is_inside_tree():return
	await get_tree().process_frame
	if is_instance_valid(list):list.scroll_horizontal = maxi(0,int(boxes[active].get_center().x-780))

func alt() -> void:
	u.open_research(slot,active)

func accept() -> void:
	_act()

func _act() -> void:
	var o = offer(active,-1,true)
	if o.action.is_valid():o.action.call()

func _lane(i: int) -> float:
	var kids = data[i].children
	if kids.is_empty():
		lanes[i] = float(rows)
		rows += 1
	else:
		var y = 0.
		for child in kids:y += _lane(child)
		lanes[i] = y/kids.size()
	return lanes[i]

func _board() -> void:
	var w = minf(step-36.,206.)
	var room = 536./rows
	var h = minf(158.,floorf(room)-13)
	var gap = minf(182.,room)
	for n in tiers:
		numbers[n+1] = line(board,ROMAN[n+1],Rect2(n*step,0,step,34),29,UI.BUY,"center","marker")
	for i in parts.size():
		var x = (data[i].tier-.5)*step
		var y = 308.+(lanes[i]-(rows-1)*.5)*gap
		boxes[i] = Rect2(roundf(x-w*.5),roundf(y-h*.5),w,h)
	board.draw.connect(_routes)
	for i in parts.size():_card(i)

func _routes() -> void:
	for highlighted in [false,true]:
		for i in parts.size():
			var parent = data[i].parent
			if parent<0 or (i in route)!=highlighted:continue
			var a = Vector2(boxes[parent].end.x,boxes[parent].get_center().y)
			var b = Vector2(boxes[i].position.x,boxes[i].get_center().y)
			var m = (a.x+b.x)*.5
			wire(board,[a,b] if a.y==b.y else [a,Vector2(m,a.y),Vector2(m,b.y),b],UI.HONEY if highlighted else UI.BUY if data[i].studied else ROUTE)

func _card(i: int) -> void:
	var box: Rect2 = boxes[i]
	var d = data[i]
	# Pierwsze kliknięcie wybiera model, a kolejne wykonuje główną czynność.
	var b = card(board,box,d.part.state,func():
		if active==i:_act()
		else:_select(i)
	)
	b.name = "Model%d"%i
	b.accessibility_name = lab_name(i)
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.set_meta("pick",func():
		_select(i)
		_centre()
	)
	b.set_meta("accept",_act)
	if i==u.study_index:b.set_meta("nav_start",true)
	cards[i] = b
	var w = box.size.x
	var h = box.size.y
	var info = status(d.part,"Założone" if i==u.s.gear[slot] else "W garażu")
	var side = h<118
	if side:
		picture(b,parts[i],Rect2(6,10,w*.36,h-20))
		var words = _split(lab_name(i),w*.6,21)
		for k in words.size():line(b,words[k],Rect2(w*.38,h*.5-13-words.size()*11+k*22-(0 if words.size()>1 else 2),w*.6,26),21,UI.INK,"center")
		line(b,info[0],Rect2(w*.38,h-34,w*.6,28),20,info[1],"center")
	else:
		picture(b,parts[i],Rect2(12,9,w-24,h-83))
		line(b,lab_name(i),Rect2(5,h-73,w-10,34),24,UI.INK,"center")
		var l = line(b,info[0],Rect2(5,h-41,w-10,32),22,info[1],"center")
		if i==u.s.gear[slot]:
			var word = l.get_theme_font("font").get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
			UI.tick(b,Vector2(w*.5-word*.5-26,h-34),17)
	b.tooltip_text = parts[i].desc

func _split(word: String, room: float, px: int) -> Array:
	if not " " in word or u.fonts.body.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x<room-8:return [word]
	var list_of = word.split(" ")
	var cut = 1 if list_of.size()==2 else 2
	return [" ".join(list_of.slice(0,cut))," ".join(list_of.slice(cut))]

func _select(i: int) -> void:
	active = i
	u.study_index = i
	route = []
	var n = i
	while n>=0:
		route.append(n)
		n = data[n].parent
	for number in numbers:numbers[number].add_theme_color_override("font_color",UI.HONEY if number==data[i].tier else UI.BUY)
	for k in cards:paint(cards[k],data[k].part.state,k==i)
	board.queue_redraw()
	if is_instance_valid(foot):
		remove_child(foot)
		foot.queue_free()
	foot = layer(self,Rect2(0,0,1600,900))
	var d = data[i]
	var mounted = d.nodes.filter(func(node):return node.state=="owned").size()
	var second = {"caption":"Modyfikacje","action":alt} if d.part.state!="owned" or u.s.gear[slot]!=i else {}
	footer(foot,i,-1,lab_name(i),parts[i].info+"   •   moduły %d/%d"%[mounted,d.nodes.size()],true,second)
