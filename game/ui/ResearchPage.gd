extends "res://ui/ResearchStyle.gd"

const Art = preload("res://ui/ModuleArt.gd")
const PARAMS = {"speed":"Prędkość","lift":"Nośność","drag":"Opór","fuel":"Paliwo","thrust":"Ciąg","power":"Siła"}
var index:int
var item:Dictionary
var d:Dictionary
var bits:int
var chosen=-2
var tiles=[]
var model
var panel:Control

# Wiersz wyznacza moduł wymagany przez kolejny model. Indeksy zachowują
# kolejność w pliku zapisu, dlatego położenie odczytujemy z gałęzi.
const ROW_Y=152.
const STEP=206.
const START_X=326.
const CARD_H=151.
# Ulepszenie poziomu nie zajmuje miejsca w dziewięciu bitach modułów.
const LEVEL=-3
var following={}
var graph:Control
var span=0.

func show_page(game,category:int):
	setup(game,category,false)
	name="Moduly"
	index=u.study_index
	item=parts[index]
	d=data[index]
	bits=u.Polar.mask(u.s,item.id)
	for child in d.children:
		var row=d.nodes[data[child].required].branch
		following[row]=child
	span=278. if following.is_empty() else 207.
	graph=_layer(self,Rect2(0,0,1164,731))
	graph.draw.connect(_routes)
	_body_card()
	for row in d.branches.size():
		_branch(row)
		if following.has(row):_successor(row,following[row])
	var node=u.study_node
	if node==LEVEL and not _can_level():node=-1
	if node==-2:
		node=-1
		if d.owned and u.s.gear[slot]==index:
			for branch in d.branches:
				for n in branch:
					if d.nodes[n].state in ["research","buy"]:
						node=n
						break
				if node>=0:break
	_select(node)

func _branch(row:int):
	var y=ROW_Y+STEP*row
	var last=START_X+3*span-34.
	var studied=0
	for n in d.branches[row]:
		if d.nodes[n].state in ["buy","owned"]:studied+=1
	text_line(graph,d.labels[row],Rect2(START_X,y-43,251,39),30,PAPER,"left","marker")
	text_line(graph,"Zbadano   %d / %d"%[studied,d.branches[row].size()],Rect2(last-181,y-40,181,34),23,MINT if studied==d.branches[row].size() else MUTED,"right")
	if following.has(row):
		text_line(graph,"Tier "+ROMAN[d.tier+1],Rect2(950,y-43,200,39),28,GOLD,"center","marker")
	elif not following.is_empty():
		text_line(graph,"Opcjonalne",Rect2(963,y+49,172,49),26,MUTED,"center")
	for col in d.branches[row].size():
		_module(d.branches[row][col],Rect2(START_X+span*col,y,span-34.,CARD_H))

func _fork(y:float) -> Array:
	var center=ROW_Y+STEP+CARD_H*.5
	var start=Vector2(278,center)
	var end=Vector2(START_X-2,y)
	if y==center:return [start,end]
	return [start,Vector2(301,center),Vector2(301,y),end]

func _routes():
	var pick=-1 if chosen<0 else d.nodes[chosen].branch
	for row in d.branches.size():
		var y=ROW_Y+STEP*row+CARD_H*.5
		var base=MINT if d.owned else EDGE
		wire(graph,_fork(y),base)
		var sequence=d.branches[row]
		for col in sequence.size():
			var n=sequence[col]
			var next=START_X+(col+1)*span
			var a=Vector2(next-34.,y)
			var studied=d.nodes[n].state in ["buy","owned"]
			var ink=MINT if studied else EDGE
			if col==sequence.size()-1:
				if not following.has(row):continue
				next=950.
			wire(graph,[a,Vector2(next-2,y)],ink)
	# Połączenia wybranego modułu podświetlamy aż do karty konstrukcji.
	if pick>=0:
		var y=ROW_Y+STEP*pick+CARD_H*.5
		wire(graph,_fork(y),GOLD,4.)
		for col in d.branches[pick].find(chosen):
			var next=START_X+(col+1)*span
			wire(graph,[Vector2(next-34.,y),Vector2(next-2,y)],GOLD,4.)

func _tile(b,n:int):
	var selected=chosen==n or (n==-1 and chosen==LEVEL)
	var part=d.part if n<0 else d.nodes[n]
	var owned=part.state=="owned"
	var blocked=part.state=="blocked"
	var tint=Color("#225352") if owned else (SLATE if blocked else Color("#254c64"))
	if selected:tint=Color("#59452a")
	var edge=GOLD if selected else (MINT if owned else (SKY if not blocked else EDGE))
	if b.is_hovered():
		tint=tint.lightened(.08)
		if not selected:edge=PAPER
	plate(b,Rect2(Vector2(0,4),b.size),INK,INK)
	plate(b,Rect2(Vector2.ZERO,b.size),tint,edge,4 if selected else 2)
	if n>=0:
		Art.draw(b,part.icon,Rect2(b.size.x*.5-43,1,86,66))
		b.draw_line(Vector2(11,117),Vector2(b.size.x-11,117),Color("#00000044"),2)
	if owned:check(b,Vector2(b.size.x-14,13),13)
	elif blocked:lock(b,Vector2(b.size.x-17,18),MUTED)

func _status(part,owned:String) -> Array:
	match part.state:
		"owned":return [owned,MINT]
		"buy":return [u.money(part.price),GOLD]
	return [u.num(part.cost)+" PN",SKY if part.state=="research" else MUTED]

func _body_card():
	text_line(self,"Tier "+ROMAN[d.tier],Rect2(26,128,252,58),39,GOLD,"center","marker")
	var b=area(self,Rect2(26,206,252,355),_select.bind(-1))
	tiles.append(b)
	b.draw.connect(_tile.bind(b,-1))
	text_line(b,lab_name(index),Rect2(10,18,232,51),37,PAPER,"center","marker")
	model=picture(b,item,Rect2(9,74,234,141))
	b.tooltip_text=item.desc
	var status=_status(d.part,"Założone" if u.s.gear[slot]==index else "W garażu")
	text_line(b,status[0],Rect2(8,216,236,48),30,status[1],"center")
	text_line(b,"Własne PN    "+u.num(d.pn),Rect2(8,265,236,39),26,SKY,"center")
	var mounted=d.nodes.filter(func(node):return node.state=="owned").size()
	text_line(b,"Moduły    %d / %d"%[mounted,d.nodes.size()],Rect2(8,305,236,39),26,MUTED,"center")
	if d.parent>=0:
		button(self,Rect2(26,590,252,54),"‹   "+lab_name(d.parent),u.open_research.bind(slot,d.parent,d.required),SLATE,26)
	if _can_level():
		button(self,Rect2(26,658,252,59),"Ulepsz sprzęt  ›",_select.bind(LEVEL),MINT,30)
	elif u.s.gear[slot]!=index:
		button(self,Rect2(26,658,252,59),"Założony model",u.open_research.bind(slot,u.s.gear[slot]),SLATE,27)
	else:
		button(self,Rect2(26,658,252,59),"Przystań",u.go.bind("work"),SLATE,27)

func _can_level()->bool:
	return d.owned and u.s.gear[slot]==index and not u.meta.empty_slot(item) and u.duo==0

func _module(n:int,box:Rect2):
	var part=d.nodes[n]
	var b=area(self,box,_select.bind(n))
	tiles.append(b)
	b.draw.connect(_tile.bind(b,n))
	var status=_status(part,"Zamontowano")
	var width=box.size.x-12.
	text_line(b,ROMAN[part.tier],Rect2(9,3,44,31),21,PAPER)
	text_line(b,part.name,Rect2(6,63,width,30),26,PAPER,"center")
	text_line(b,part.effect,Rect2(6,90,width,26),22,MINT,"center")
	text_line(b,status[0],Rect2(6,118,width,31),23,status[1],"center")

func _successor(row:int,i:int):
	var next=data[i]
	var b=area(self,Rect2(950,ROW_Y+STEP*row,200,CARD_H),u.open_research.bind(slot,i))
	b.tooltip_text=parts[i].desc
	b.draw.connect(func():
		plate(b,Rect2(Vector2(0,4),b.size),INK,INK)
		var edge=MINT if next.owned else (EDGE if next.part.state=="blocked" else SKY)
		plate(b,Rect2(Vector2.ZERO,b.size),SLATE.lightened(.12) if b.is_hovered() else SLATE,GOLD if b.is_hovered() else edge)
		if next.owned:check(b,Vector2(185,13),13)
		elif next.part.state=="blocked":lock(b,Vector2(182,18),MUTED)
	)
	picture(b,parts[i],Rect2(11,4,178,78))
	text_line(b,lab_name(i),Rect2(6,80,188,35),27,PAPER,"center")
	var status=_status(next.part,"W garażu")
	text_line(b,status[0],Rect2(6,115,188,34),23,status[1],"center")

func _select(n:int):
	if chosen==n:return
	chosen=n
	graph.queue_redraw()
	u.study_node=n
	for b in tiles:b.queue_redraw()
	if is_instance_valid(panel):
		remove_child(panel)
		panel.queue_free()
	panel=_layer(self,Rect2(0,0,1600,900))
	var with_part=bits if n<0 else bits|(1<<n)
	if item.art!="none":
		model.mounts[item.id]=with_part
		model.queue_redraw()
	if n==LEVEL:
		_level_panel()
	else:
		_stats(with_part)
		_footer(n)

func _level_panel():
	var rank=int(u.s.ench.get(item.id,0))
	var cost=u.meta.enchantment_cost(rank)
	var price=u.money(cost)+("   +   1 serce" if rank>=10 else "")
	var stat=u.meta.NAMES[u.meta.attribute(slot,item)]
	var p=_layer(panel,Rect2(1179,126,390,588))
	p.draw.connect(func():
		plate(p,Rect2(0,0,390,588),Color("#102b37"),MINT)
		for y in [88,310]:p.draw_line(Vector2(15,y),Vector2(375,y),EDGE,2)
	)
	text_line(p,"Poziom sprzętu",Rect2(18,9,355,70),42,GOLD,"left","marker")
	text_line(p,stat,Rect2(18,110,354,51),31,PAPER)
	for j in 2:
		var gain=String.num(u.meta.enchantment(rank+j)*100.,2).replace(".",",")
		text_line(p,"Poziom  +%d"%(rank+j),Rect2(19,174+j*60,180,51),28,MUTED if j==0 else MINT)
		text_line(p,"+"+gain+"%",Rect2(206,174+j*60,164,51),36,PAPER if j==0 else MINT,"right","marker")
	text_line(p,"Serca morsa     ×%d"%u.s.hearts,Rect2(18,325,351,61),31,PAPER)
	text_line(p,"Od +11 każdy poziom kosztuje",Rect2(18,391,353,43),26,MUTED)
	text_line(p,"dodatkowo jedno serce.",Rect2(18,431,353,43),26,MUTED)
	button(p,Rect2(22,496,346,66),"Wybierz bossa  ›",u.go.bind("bosses"),SLATE,29)
	var missing=maxi(0,cost-u.s.cash)
	var heart_missing=rank>=10 and u.s.hearts<1
	var label="Ulepsz na +%d"%(rank+1)
	if missing:label="Brakuje "+u.money(missing)
	elif heart_missing:label="Brakuje serca"
	text_line(panel,lab_name(index),Rect2(41,759,439,59),45,PAPER,"left","marker")
	text_line(panel,"Poziom  +%d   →   +%d"%[rank,rank+1],Rect2(42,818,438,58),32,MINT)
	text_line(panel,"Koszt     "+price,Rect2(503,768,643,53),32,GOLD)
	text_line(panel,"Ulepszenie zostaje na tym modelu.",Rect2(503,821,643,48),27,MUTED)
	button(panel,Rect2(1179,776,389,86),label,u.meta.improve.bind(u,slot),SLATE if missing or heart_missing else GOLD,40)

func _signed(v:int) -> String:
	return ("+" if v>0 else "")+str(v)+"%"

func _stats(with_part:int):
	var before=u.research.preview(slot,index,bits)
	var after=u.research.preview(slot,index,with_part)
	var p=_layer(panel,Rect2(1179,126,390,588))
	p.draw.connect(func():
		plate(p,Rect2(0,0,390,588),Color("#102b37"),EDGE)
		p.draw_rect(Rect2(2,89,386,2),EDGE)
		for j in 6:
			var y=199+61*j
			var key=PARAMS.keys()[j]
			var change=before[key]!=after[key]
			if change or j%2==0:p.draw_rect(Rect2(2,y,386,61),Color("#68efc723" if change else "#deffff08"))
			if change:p.draw_rect(Rect2(2,y,4,61),MINT)
			wire(p,[Vector2(254,y+31),Vector2(277,y+31)],MINT if change else EDGE,2.4)
	)
	text_line(p,lab_name(index),Rect2(19,5,353,46),35,PAPER,"left","marker")
	text_line(p,item.info,Rect2(20,48,350,34),24,MUTED)
	text_line(p,"Premie modułów",Rect2(20,101,350,53),32,GOLD,"left","marker")
	text_line(p,"Teraz",Rect2(141,154,95,36),21,MUTED,"right")
	text_line(p,"Po montażu",Rect2(245,154,127,36),21,MUTED,"right")
	var j=0
	for key in PARAMS:
		var y=199+61*j
		var change=before[key]!=after[key]
		text_line(p,PARAMS[key],Rect2(20,y,130,61),25,PAPER)
		text_line(p,_signed(before[key]),Rect2(151,y,85,61),25,MUTED,"right")
		text_line(p,_signed(after[key]),Rect2(283,y,87,61),28,MINT if change else PAPER,"right")
		j+=1

func _footer(n:int):
	var part=d.part if n<0 else d.nodes[n]
	var title=lab_name(index) if n<0 else part.name
	var effect=item.info if n<0 else part.effect
	var source=d.parent if n<0 and d.parent>=0 else index
	var pn=part.pn if n<0 else d.pn
	var caption=""
	var action=u.study_action.bind(slot,index,n)
	var hint=""
	var detail=""
	var tint=GOLD
	var color=PAPER
	match part.state:
		"blocked":
			tint=SLATE
			if n<0:
				caption="Pokaż wymagany moduł"
				hint="Wymagany moduł   •   "+lab_name(source)
				detail=required_path(source,d.required)
				action=u.open_research.bind(slot,source,d.required)
			elif not d.owned:
				caption="Pokaż model"
				hint="Najpierw kup tę konstrukcję"
				detail=lab_name(index)
				action=_select.bind(-1)
			else:
				caption=d.nodes[part.prev].name
				hint="Najpierw zbadaj poprzedni moduł"
				detail=caption+"   →   "+title
				action=_select.bind(part.prev)
		"owned":
			if n<0 and u.s.gear[slot]!=index:
				caption="Załóż"
				hint="Masz już ten model"
				detail="Załóż go, żeby zdobywać dla niego PN."
			else:
				caption="Założone" if n<0 else "Zamontowano"
				hint="Premie naliczają się podczas lotu"
				detail="Użyj tej konstrukcji, żeby zdobywać dla niej PN."
				action=Callable()
		"buy":
			tint=LIME
			caption=("Kup i załóż" if n<0 else "Zamontuj")+"   "+u.money(part.price)
			hint="Badanie ukończone"
			detail="Pieniądze po zakupie    "+u.money(maxi(0,u.s.cash-part.price))
			if u.s.cash<part.price:
				detail="Brakuje "+u.money(part.price-u.s.cash)
				color=WARN
				action=Callable()
		"research":
			caption="Zbadaj   "+u.num(part.cost)+" PN"
			hint=lab_name(source)+"   •   "+u.num(mini(pn,part.cost))+" PN   +   "+u.num(maxi(0,part.cost-pn))+" wolnych PN"
			detail="Po badaniu kup za "+u.money(part.price)
			if pn+d.free<part.cost:
				hint="Brakuje "+u.num(part.cost-pn-d.free)+" PN"
				detail="Zdobądź PN w locie • "+lab_name(source)
				color=WARN
				action=Callable()
				if u.s.gear[slot]!=source:
					caption="Pokaż sprzęt"
					tint=SLATE
					action=_select.bind(-1) if source==index else u.open_research.bind(slot,source)
	text_line(panel,title,Rect2(41,759,439,59),45,PAPER,"left","marker")
	text_line(panel,effect,Rect2(42,818,438,58),32,MINT)
	text_line(panel,hint,Rect2(503,768,643,53),30,color)
	text_line(panel,detail,Rect2(503,821,643,48),27,WARN if detail.begins_with("Brakuje") else MUTED)
	var rect=Rect2(1179,776,389,86)
	if action.is_valid():button(panel,rect,caption,action,tint,37)
	else:text_line(panel,caption,rect,35,MINT if part.state=="owned" else MUTED,"center","marker")
