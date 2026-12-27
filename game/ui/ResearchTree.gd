extends "res://ui/ResearchStyle.gd"

## Współrzędne wynikają z rzeczywistych warunków odblokowania. Każda końcówka
## linii dostaje osobny pas, a poprzednicy leżą pomiędzy swoimi następcami.
var lanes = {}
var rows=0
var tiers=0
var cols=0
var first=1
var boxes={}
var cards={}
var numbers={}
var active=-1
var route=[]
var board:Control
var footer:Control
var zoom=false

func show_page(game,category:int):
	setup(game,category,true)
	name="ResearchTree"
	_lane(0)
	var total=0
	for entry in data:
		tiers=maxi(tiers,entry.tier)
		if entry.owned:total+=1
	text_line(self,"Drzewko rozwoju",Rect2(37,111,355,65),50,PAPER,"left","marker")
	text_line(self,"W garażu   %d / %d"%[total,parts.size()],Rect2(393,118,214,55),27,MUTED)
	active=u.study_index
	_board()

func _lane(i:int) -> float:
	var kids=data[i].children
	if kids.is_empty():
		lanes[i]=float(rows)
		rows+=1
	else:
		var y=0.0
		for child in kids:y+=_lane(child)
		lanes[i]=y/kids.size()
	return lanes[i]

func _zoom():
	zoom=not zoom
	first=clampi(data[active].tier-3,1,maxi(1,tiers-6)) if zoom else 1
	_board()

func _shift(n:int):
	var start=clampi(first+n,1,tiers-cols+1)
	if start!=first:
		first=start
		_board()

func _input(e):
	if not zoom or not is_inside_tree():return
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP:_shift(-1)
		elif e.button_index==MOUSE_BUTTON_WHEEL_DOWN:_shift(1)
	if e is InputEventKey and e.pressed:
		if e.keycode==KEY_LEFT:_shift(-1)
		elif e.keycode==KEY_RIGHT:_shift(1)

func _board():
	if is_instance_valid(board):
		remove_child(board)
		board.queue_free()
	board=_layer(self,Rect2(0,0,1600,740))
	cards.clear()
	numbers.clear()
	boxes.clear()
	cols=mini(7,tiers) if zoom else tiers
	var step=1552.0/cols
	var w=floorf(step-clampf(step*.20,25,48))
	var h=minf(181,floorf(475.0/rows)-17)
	var gap=minf(242,482.0/rows)
	button(board,Rect2(1377,116,187,54),"Całe drzewko" if zoom else "Powiększ  +",_zoom,SLATE,27)
	if zoom:
		if first>1:button(board,Rect2(1089,116,64,54),"<",_shift.bind(-1))
		if first+cols<=tiers:button(board,Rect2(1291,116,64,54),">",_shift.bind(1))
		text_line(board,ROMAN[first]+" – "+ROMAN[first+cols-1],Rect2(1157,116,129,54),28,GOLD,"center")
		text_line(board,"Przewijaj kółkiem myszy",Rect2(690,117,379,53),24,MUTED,"right")
	else:
		text_line(board,"Wybierz model, żeby zobaczyć jego cztery moduły",Rect2(672,117,674,53),26,MUTED,"right")
	for col in cols:
		var left=24+col*step
		var number=col+first
		numbers[number]=text_line(board,ROMAN[number],Rect2(left,186,step,43),29,MUTED,"center","marker")
	for i in parts.size():
		var x=24+(data[i].tier-first+.5)*step
		var y=478+(lanes[i]-(rows-1)*.5)*gap
		boxes[i]=Rect2(roundf(x-w*.5),roundf(y-h*.5),w,h)
	board.draw.connect(_routes.bind(board,step))
	if data[active].tier<first or data[active].tier>=first+cols:
		for i in parts.size():
			if data[i].tier==first+floori(cols*.5):
				active=i
				break
	for i in parts.size():
		if data[i].tier>=first and data[i].tier<first+cols:_card(i)
	_focus(active,true)

func _routes(p,step:float):
	p.draw_rect(Rect2(24,184,1552,46),Color("#061c2859"))
	for j in cols+1:
		var x=24+j*step
		p.draw_line(Vector2(x,185),Vector2(x,718),Color("#afdbe81a"),1)
		p.draw_line(Vector2(x,219),Vector2(x,230),EDGE,2)
	for highlighted in [false,true]:
		for i in parts.size():
			var parent=data[i].parent
			if parent<0 or ((i in route)!=highlighted):continue
			if not cards.has(i) and not cards.has(parent):continue
			var a=Vector2(boxes[parent].end.x,boxes[parent].get_center().y)
			var b=Vector2(boxes[i].position.x,boxes[i].get_center().y)
			var ink=GOLD if highlighted else (MINT if data[i].studied else Color("#7296a5"))
			a.x=maxf(5,a.x)
			b.x=minf(1595,b.x)
			var m=(a.x+b.x)*.5
			if not cards.has(parent):a.y=b.y
			if not cards.has(i):b.y=a.y
			var points=[a,b] if a.y==b.y else [a,Vector2(m,a.y),Vector2(m,b.y),b]
			wire(p,points,ink,4 if highlighted else 2.5)

func _face(b,i:int):
	var w=b.size.x
	var h=b.size.y
	var d=data[i]
	var owned=d.owned
	var tint=Color("#225352") if owned else (Color("#285070") if d.part.state!="blocked" else SLATE)
	var edge=MINT if owned else (SKY if d.part.state!="blocked" else EDGE)
	if i in route:edge=GOLD
	if active==i:
		tint=Color("#59452a")
		edge=GOLD
	plate(b,Rect2(0,4,w,h),INK,INK)
	plate(b,Rect2(0,0,w,h),tint,edge,4 if active==i else 2)
	b.draw_rect(Rect2(2,h-36,w-4,2),Color("#06121a77"))
	if d.owned:check(b,Vector2(w-9,7),12)
	elif d.locked or d.part.state=="blocked":lock(b,Vector2(w-13,13),MUTED)

func _card(i:int):
	var box:Rect2=boxes[i]
	var b=area(board,box,u.open_research.bind(slot,i))
	cards[i]=b
	b.draw.connect(_face.bind(b,i))
	b.mouse_entered.connect(_focus.bind(i))
	var w=box.size.x
	var h=box.size.y
	var d=data[i]
	var word=lab_name(i)
	var split=word.split(" ")
	var px=25 if zoom else 22
	var big=split.size()>1 and u.fonts.body.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>w-10
	var lines=2 if big else 1
	var offset=h-40-23*lines
	picture(b,parts[i],Rect2(5,12,w-10,offset-12))
	for k in lines:
		var part=word
		if big:
			var cut=1 if split.size()==2 else 2
			part=" ".join(split.slice(0,cut)) if k==0 else " ".join(split.slice(cut))
		text_line(b,part,Rect2(5,offset+23*k,w-10,24),px,PAPER,"center")
	var state=d.part.state
	var info=u.num(d.part.cost)+" PN"
	var color=MUTED
	if i==u.s.gear[slot]:
		info="Założone"
		color=MINT
	elif d.owned:
		info="W garażu"
		color=MINT
	elif d.locked:
		info="Omega"
		color=SAND
	elif state=="research":color=SKY
	elif state=="buy":
		info=u.money(d.part.price)
		color=GOLD
	text_line(b,info,Rect2(6,h-35,w-12,32),22,color,"center")

func _focus(i:int,rebuild=false):
	if active==i and not rebuild:return
	active=i
	for number in numbers:
		numbers[number].add_theme_color_override("font_color",GOLD if number==data[i].tier else MUTED)
	route=[]
	var n=i
	while n>=0:
		route.append(n)
		n=data[n].parent
	board.queue_redraw()
	for card in cards.values():card.queue_redraw()
	if is_instance_valid(footer):
		remove_child(footer)
		footer.queue_free()
	footer=_layer(self,Rect2(0,750,1600,150))
	var d=data[i]
	picture(footer,parts[i],Rect2(25,4,208,132))
	text_line(footer,lab_name(i),Rect2(252,12,440,59),45,PAPER,"left","marker")
	var mounted=d.nodes.filter(func(node):return node.state=="owned").size()
	text_line(footer,"Tier %s    •    Moduły  %d / 4    •    %s PN"%[ROMAN[d.tier],mounted,u.num(d.pn)],Rect2(252,74,427,46),27,MUTED)
	var hint=parts[i].info
	var heading="Parametry podstawowe"
	if d.locked:
		heading="Katalog Omega"
		hint="Odblokuj go za PB w sklepie bonusowym."
	elif d.part.state=="blocked":
		var prev=data[d.parent]
		heading="Wymaga badań   •   "+lab_name(d.parent)
		hint=prev.nodes[0].name+"   →   "+prev.nodes[1].name
	elif d.part.state=="research":
		heading="Badania   •   "+lab_name(d.parent)
		hint="Koszt %s PN    •    Dostępne %s PN"%[u.num(d.part.cost),u.num(d.part.pn+d.free)]
	elif d.part.state=="buy":
		heading="Projekt zbadany"
		hint="Kup konstrukcję za "+u.money(d.part.price)
	text_line(footer,heading,Rect2(725,15,497,49),27,MUTED)
	text_line(footer,hint,Rect2(725,64,497,60),32,GOLD)
	button(footer,Rect2(1263,27,293,85),"Moduły",u.open_research.bind(slot,i),GOLD,41)
