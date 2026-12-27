extends "res://ui/ResearchStyle.gd"

## Modyfikacje jednego modelu. Trzy gałęzie po trzy moduły, a na końcu gałęzi
## konstrukcja, którą odblokowują. Po prawej widać liczby przed montażem i po nim.
const Art = preload("res://ui/ModuleArt.gd")
const PARAMS = {"speed":"Prędkość","lift":"Nośność","drag":"Opór","fuel":"Paliwo","thrust":"Ciąg","power":"Siła"}
# Indeksy zachowują kolejność w pliku zapisu, dlatego położenie odczytujemy z gałęzi.
const ROW_Y = 212.
const STEP = 182.
const START_X = 326.
const CARD_H = 134.
const SIDE = Rect2(1200,112,375,628)
# Ulepszenie poziomu nie zajmuje miejsca w dziewięciu bitach modułów.
const LEVEL = -3
var index: int
var item: Dictionary
var d: Dictionary
var bits: int
var chosen := -2
var tiles = {}
var model
var panel: Control
var following = {}
var graph: Control
var span := 0.

func setup(game, category: int) -> void:
	setup_cards(game,category)
	name = "Moduly"
	index = u.study_index
	item = parts[index]
	d = data[index]
	bits = u.Polar.mask(u.s,item.id)
	for child in d.children:following[d.nodes[data[child].required].branch] = child
	span = 288. if following.is_empty() else 210.
	graph = layer(self,size_box())
	graph.draw.connect(_routes)
	_body_card()
	for row in d.branches.size():
		_branch(row)
		if following.has(row):_successor(row,following[row])
	var node = u.study_node
	if node==LEVEL and not _can_level():node = -1
	if node==-2:node = _first_open()
	(tiles[node] if tiles.has(node) else tiles[-1]).set_meta("nav_start",true)
	_select(node)
	u.shell.hints([["move","moduł"],["accept","zbadaj / zamontuj"],["alt","poziom sprzętu" if _can_level() else "drzewko"],["sub","kategoria"],["back","drzewko"],["fly","leć"]])

static func size_box() -> Rect2:
	return Rect2(0,0,1600,900)

func _first_open() -> int:
	if d.owned and u.s.gear[slot]==index:
		for branch in d.branches:
			for n in branch:
				if d.nodes[n].state in ["research","buy"]:return n
	return -1

func alt() -> void:
	if _can_level():_select(LEVEL if chosen!=LEVEL else -1)
	else:u.open_tree(slot,index)

func accept() -> void:
	_act()

func _act() -> void:
	if chosen==LEVEL:
		u.meta.improve(u,slot)
		return
	var o = offer(index,chosen,false)
	if o.action.is_valid():o.action.call()

func _branch(row: int) -> void:
	var y = ROW_Y+STEP*row
	var last = START_X+3*span-34.
	var studied = 0
	for n in d.branches[row]:
		if d.nodes[n].state in ["buy","owned"]:studied += 1
	line(graph,d.labels[row],Rect2(START_X,y-43,280,39),29,UI.PAPER,"left","marker")
	line(graph,"%d / %d"%[studied,d.branches[row].size()],Rect2(last-121,y-42,121,34),24,UI.BUY,"right")
	if following.has(row):line(graph,"Tier "+ROMAN[d.tier+1],Rect2(960,y-43,214,39),27,UI.HONEY,"center","marker")
	elif not following.is_empty():line(graph,"Tylko premia",Rect2(963,y+42,200,49),25,UI.BUY,"center")
	for col in d.branches[row].size():
		_module(d.branches[row][col],Rect2(START_X+span*col,y,span-32.,CARD_H))

func _fork(y: float) -> Array:
	var center = ROW_Y+STEP+CARD_H*.5
	if y==center:return [Vector2(278,center),Vector2(START_X,y)]
	return [Vector2(278,center),Vector2(303,center),Vector2(303,y),Vector2(START_X,y)]

func _routes() -> void:
	var pick = -1 if chosen<0 else d.nodes[chosen].branch
	var order = range(d.branches.size())
	order.sort_custom(func(a,b):return a!=pick and b==pick)
	for row in order:
		var y = ROW_Y+STEP*row+CARD_H*.5
		wire(graph,_fork(y),UI.HONEY if row==pick else UI.BUY if d.owned else ROUTE)
		var sequence = d.branches[row]
		var until = sequence.find(chosen) if row==pick else -1
		for col in sequence.size():
			var next = START_X+(col+1)*span
			var a = Vector2(next-32.,y)
			if col==sequence.size()-1:
				if not following.has(row):continue
				next = 960.
			wire(graph,[a,Vector2(next,y)],UI.HONEY if col<until else UI.BUY if d.nodes[sequence[col]].state in ["buy","owned"] else ROUTE)

func _tile(n: int, b: Button) -> void:
	tiles[n] = b
	b.name = "Node%d"%(n+1)
	b.set_meta("pick",_select.bind(n))
	b.set_meta("accept",_act)

func _body_card() -> void:
	var b = card(self,Rect2(28,172,250,372),d.part.state,_select.bind(-1))
	_tile(-1,b)
	b.accessibility_name = lab_name(index)
	line(b,"Tier "+ROMAN[d.tier],Rect2(12,8,226,36),26,COPPER,"center","marker")
	line(b,lab_name(index),Rect2(8,40,234,48),35,UI.INK,"center","marker")
	model = picture(b,item,Rect2(9,90,232,148))
	var info = status(d.part,"Założone" if u.s.gear[slot]==index else "W garażu")
	line(b,info[0],Rect2(8,240,234,40),28,info[1],"center")
	line(b,"Własne PN   "+u.num(d.pn),Rect2(8,281,234,36),25,Color("#176a8e"),"center")
	var mounted = d.nodes.filter(func(node):return node.state=="owned").size()
	line(b,"Moduły   %d / %d"%[mounted,d.nodes.size()],Rect2(8,318,234,36),25,UI.GREY,"center")
	var y = 560.
	if _can_level():
		UI.button(u,self,Rect2(28,y,250,56),_select.bind(LEVEL),"Poziom sprzętu",28,UI.BUY).name = "Level"
		y += 66
	if d.parent>=0:
		UI.button(u,self,Rect2(28,y,250,52),u.open_research.bind(slot,d.parent,d.required),"‹  "+lab_name(d.parent),25).name = "Parent"
		y += 62
	UI.button(u,self,Rect2(28,y,250,52),u.open_tree.bind(slot,index),"Drzewko",27).name = "Tree"

func _can_level() -> bool:
	return d.owned and u.s.gear[slot]==index and not u.meta.empty_slot(item) and u.duo==0

func _module(n: int, box: Rect2) -> void:
	var part = d.nodes[n]
	var b = card(self,box,part.state,_select.bind(n))
	_tile(n,b)
	b.accessibility_name = part.name
	b.draw.connect(func():Art.draw(b,part.icon,Rect2(b.size.x*.5-38,6,76,55)))
	var info = status(part,"Zamontowano")
	var width = box.size.x-12.
	line(b,ROMAN[part.tier],Rect2(10,5,44,28),21,COPPER,"left","marker")
	line(b,part.name,Rect2(6,55,width,29),24,UI.INK,"center")
	line(b,part.effect,Rect2(6,79,width,26),21,UI.TEAL,"center")
	line(b,info[0],Rect2(6,101,width,28),21,info[1],"center")

func _successor(row: int, i: int) -> void:
	var next = data[i]
	var b = card(self,Rect2(960,ROW_Y+STEP*row,214,CARD_H),"owned" if next.owned else next.part.state,u.open_research.bind(slot,i))
	b.name = "Next%d"%row
	b.accessibility_name = lab_name(i)
	b.tooltip_text = parts[i].desc
	picture(b,parts[i],Rect2(11,7,192,66))
	line(b,lab_name(i),Rect2(6,72,202,31),25,UI.INK,"center")
	var info = status(next.part,"W garażu")
	line(b,info[0],Rect2(6,100,202,29),22,info[1],"center")

func _select(n: int) -> void:
	if chosen==n:return
	chosen = n
	graph.queue_redraw()
	u.study_node = n
	for k in tiles:paint(tiles[k],d.part.state if k<0 else d.nodes[k].state,k==n)
	if is_instance_valid(panel):
		remove_child(panel)
		panel.queue_free()
	panel = layer(self,size_box())
	var with_part = bits if n<0 else bits|(1<<n)
	if item.art!="none":
		model.mounts[item.id] = with_part
		model.queue_redraw()
	if n==LEVEL:_level_panel()
	else:
		_stats(with_part)
		footer(panel,index,n,lab_name(index) if n<0 else d.nodes[n].name,item.info if n<0 else d.nodes[n].effect,false)

func _board(title: String) -> Panel:
	var p = UI.panel(panel,SIDE,UI.PAPER,18,5,5)
	UI.panel(p,Rect2(5,5,SIDE.size.x-10,66),UI.ORANGE,12,0,0)
	line(p,title,Rect2(18,4,SIDE.size.x-36,66),36,UI.INK,"left","marker")
	return p

func _level_panel() -> void:
	var rank = int(u.s.ench.get(item.id,0))
	var cost = u.meta.enchantment_cost(rank)
	var stat = u.meta.NAMES[u.meta.attribute(slot,item)]
	var p = _board("Poziom sprzętu")
	line(p,lab_name(index),Rect2(20,80,335,46),30)
	line(p,stat,Rect2(20,122,335,40),27,UI.TEAL)
	for j in 2:
		var gain = String.num(u.meta.enchantment(rank+j)*100.,2).replace(".",",")
		var box = UI.panel(p,Rect2(18,176+j*72,339,62),OWNED if j else UI.SAND,12,0,0)
		line(box,"Poziom +%d"%(rank+j),Rect2(14,0,165,60),27,UI.INK)
		line(box,"+"+gain+"%",Rect2(180,0,146,60),33,UI.TEAL if j else UI.INK,"right","marker")
	line(p,"Serca morsa   ×%d"%u.s.hearts,Rect2(20,340,335,46),29)
	UI.text_block(u,p,"Od poziomu +11 każdy kolejny kosztuje też jedno serce. Serca wypadają z bossów.",Rect2(22,388,331,92),23,UI.GREY,"left")
	UI.button(u,p,Rect2(20,540,335,60),u.go.bind("expeditions"),"Wybierz bossa",28).name = "Boss"
	var missing = maxi(0,cost-u.s.cash)
	var short = rank>=10 and u.s.hearts<1
	var label = "Brakuje "+u.money(missing) if missing else "Brakuje serca" if short else "Ulepsz na +%d"%(rank+1)
	var foot = UI.panel(panel,FOOT,UI.PAPER,16,5,5)
	line(foot,lab_name(index),Rect2(18,2,380,45),35,UI.INK,"left","marker")
	line(foot,"Poziom +%d  na  +%d"%[rank,rank+1],Rect2(18,43,380,35),24,UI.TEAL)
	line(foot,"Koszt   "+u.money(cost)+("  i  1 serce" if rank>=10 else ""),Rect2(420,5,430,38),26)
	line(foot,"Ulepszenie zostaje na tym modelu.",Rect2(420,42,430,34),22,UI.GREY)
	UI.button(u,foot,Rect2(874,12,270,58),u.meta.improve.bind(u,slot),label,29,UI.TRACK if missing or short else UI.BUY).name = "Main"

static func _signed(v: int) -> String:
	return ("+" if v>0 else "")+str(v)+"%"

func _stats(with_part: int) -> void:
	var before = u.research.preview(slot,index,bits)
	var after = u.research.preview(slot,index,with_part)
	var p = _board("Premie modułów")
	line(p,"Teraz",Rect2(150,76,88,34),21,UI.GREY,"right")
	line(p,"Po montażu",Rect2(242,76,116,34),21,UI.GREY,"right")
	var j = 0
	for key in PARAMS:
		var change = before[key]!=after[key]
		var row = UI.panel(p,Rect2(14,112+j*82,347,74),OWNED if change else UI.SAND,12,0,0)
		line(row,PARAMS[key],Rect2(13,3,140,38),25)
		line(row,_signed(before[key]),Rect2(148,3,76,38),24,UI.GREY,"right")
		line(row,_signed(after[key]),Rect2(240,3,95,38),28,UI.TEAL if change else UI.INK,"right")
		var now = absf(before[key])/60.
		UI.meter(row,Rect2(14,46,319,16),now,UI.GREEN,absf(after[key])/60. if change else 0.)
		j += 1
