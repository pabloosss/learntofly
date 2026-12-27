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
	text_line(self,"Modele   %d / %d"%[total,parts.size()],Rect2(390,105,192,43),26,MINT,"center")
	for i in parts.size():
		var step=180./parts.size()
		UI.panel(self,Rect2(395+step*i,152,step-2,7),MINT if i<total else EDGE,2,0,0)
	if slot>=2 and u.s.gear[slot]!=0:
		var action="Zdejmij dopalacz" if slot==2 else "Zdejmij gadżet"
		button(self,Rect2(611,116,227,54),action,u.equip.bind(slot,0),SLATE,25)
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
	var h=minf(181,floorf(482.0/rows)-12)
	var gap=minf(242,482.0/rows)
	if tiers>7:button(board,Rect2(1377,116,187,54),"Całe drzewko" if zoom else "Powiększ  +",_zoom,SLATE,27)
	if zoom:
		if first>1:button(board,Rect2(1089,116,64,54),"<",_shift.bind(-1))
		if first+cols<=tiers:button(board,Rect2(1291,116,64,54),">",_shift.bind(1))
		text_line(board,ROMAN[first]+" – "+ROMAN[first+cols-1],Rect2(1157,116,129,54),28,GOLD,"center")
		text_line(board,"Przewijaj kółkiem myszy",Rect2(850,117,217,53),24,MUTED,"right")
	else:
		text_line(board,"Wybierz model, by go założyć lub rozwinąć.",Rect2(851,117,495,53),26,MUTED,"right")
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
	if h>=130:b.draw_rect(Rect2(2,h-36,w-4,2),Color("#06121a77"))
	var side=h<130 and w>=162
	if i==u.s.gear[slot] and not side:
		# Wyróżnik pozostaje na założonej części podczas podglądu innej gałęzi.
		b.draw_colored_polygon(PackedVector2Array([Vector2(4,17),Vector2(17,4),Vector2(31,4),Vector2(4,31)]),MINT)
	if d.owned:check(b,Vector2(9 if side else w-9,7),12)
	elif d.part.state=="blocked":lock(b,Vector2(13 if side else w-13,13),MUTED)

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
	var state=d.part.state
	var info=u.num(d.part.cost)+" PN"
	var color=MUTED
	if i==u.s.gear[slot]:
		info="Założone"
		color=MINT
	elif d.owned:
		info="W garażu"
		color=MINT
	elif state=="research":color=SKY
	elif state=="buy":
		info=u.money(d.part.price)
		color=GOLD
	# Przy czterech i pięciu odnogach rysunek i nazwa dzielą jeden rząd.
	# W bardzo wąskiej kolumnie koszt pozostaje w stopce i dymku.
	var compact=h<130
	var side=compact and w>=162
	var art_width=floorf(w*.37) if side else 0.
	var name_width=w-10.-art_width
	var px=(22 if side else 19) if compact else (25 if zoom else 22)
	var lines=[word]
	if " " in word and u.fonts.body.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>name_width-6.:
		var split=word.split(" ")
		var cut=1 if split.size()==2 else 2
		lines=[" ".join(split.slice(0,cut))," ".join(split.slice(cut))]
	var line_h=20. if compact else 23.
	var offset=(h-40 if not compact else h-5)-line_h*lines.size()
	if side:
		picture(b,parts[i],Rect2(5,6,art_width-5,h-12))
		offset=(h-23.-line_h*lines.size())*.5
		text_line(b,info,Rect2(5+art_width,h-32,name_width,28),20,color,"center")
	else:
		var top=4 if compact else 11
		picture(b,parts[i],Rect2(5,top,w-10,maxf(1,offset-top)))
		if not compact:text_line(b,info,Rect2(6,h-35,w-12,32),22,color,"center")
	for k in lines.size():
		text_line(b,lines[k],Rect2(5+art_width,offset+line_h*k,name_width,line_h+1),px,PAPER,"center")
	b.tooltip_text=word+"   •   "+info+"\n"+parts[i].desc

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
	text_line(footer,"Tier %s    •    Moduły  %d / %d    •    %s PN"%[ROMAN[d.tier],mounted,d.nodes.size(),u.num(d.pn)],Rect2(252,74,427,46),27,MUTED)
	var hint=parts[i].info
	var heading="Parametry podstawowe"
	if d.part.state=="blocked":
		heading="Wymaga badań   •   "+lab_name(d.parent)
		hint=required_path(d.parent,d.required)
	elif d.part.state=="research":
		heading="Badania   •   "+lab_name(d.parent)
		hint="Koszt %s PN    •    Dostępne %s PN"%[u.num(d.part.cost),u.num(d.part.pn+d.free)]
	elif d.part.state=="buy":
		heading="Projekt zbadany"
		hint="Kup konstrukcję za "+u.money(d.part.price)
	text_line(footer,heading,Rect2(725,15,497,49),27,MUTED)
	text_line(footer,hint,Rect2(725,64,497,60),32,GOLD)
	var caption="Moduły"
	if d.part.state=="blocked":caption="Wymagania"
	elif d.part.state=="research":caption="Badanie modelu"
	elif d.part.state=="buy":caption="Zakup modelu"
	elif i!=u.s.gear[slot]:caption="Zmień model"
	button(footer,Rect2(1263,27,293,85),caption,u.open_research.bind(slot,i),GOLD,38)
