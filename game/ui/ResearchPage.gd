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

func show_page(game,category:int):
	setup(game,category,false)
	name="Moduly"
	index=u.study_index
	item=parts[index]
	d=data[index]
	bits=u.Polar.mask(u.s,item.id)
	_diagram()
	_body_card()
	for n in 4:_module(n)
	for k in d.children.size():_successor(k,d.children[k])
	var node=u.study_node
	if node==-2:
		node=-1
		if d.owned:
			for n in 4:
				if d.nodes[n].state in ["research","buy"]:
					node=n
					break
	_select(node)

func _diagram():
	var graph=_layer(self,Rect2(0,0,1164,731))
	text_line(graph,"Tier "+ROMAN[d.tier],Rect2(31,130,313,53),40,GOLD,"center","marker")
	text_line(graph,"Moduły",Rect2(402,125,465,52),39,PAPER,"left","marker")
	var unlock=not d.children.is_empty()
	text_line(graph,"Zbadaj oba, by przejść dalej" if unlock else "Główna linia badań",Rect2(403,172,476,34),24,SKY)
	text_line(graph,"Opcjonalne",Rect2(402,438,476,50),34,PAPER,"left","marker")
	if unlock:text_line(graph,"Tier "+ROMAN[d.tier+1],Rect2(943,130,203,53),38,GOLD,"center","marker")
	graph.draw.connect(func():
		for k in 2:
			var y=319+270*k
			var first=MINT if d.owned else EDGE
			var second=MINT if d.nodes[k*2].state in ["buy","owned"] else EDGE
			wire(graph,[Vector2(341,427),Vector2(370,427),Vector2(370,y),Vector2(401,y)],first)
			wire(graph,[Vector2(607,y),Vector2(671,y)],second)
		if unlock:
			var line=MINT if d.nodes[1].state in ["buy","owned"] else EDGE
			wire(graph,[Vector2(877,319),Vector2(941,319)],line)
			if d.children.size()==2:
				wire(graph,[Vector2(909,319),Vector2(909,589),Vector2(941,589)],line)
				graph.draw_circle(Vector2(909,319),5,line)
		else:
			graph.draw_circle(Vector2(1045,389),50,EDGE,false,3,true)
			check(graph,Vector2(1045,389),35)
	)
	if not unlock:
		text_line(graph,"Ostatni model",Rect2(940,458,211,41),28,PAPER,"center")
		text_line(graph,"w tej linii",Rect2(940,497,211,36),26,MUTED,"center")

func _tile(b,n:int):
	var selected=chosen==n
	var part=d.part if n<0 else d.nodes[n]
	var owned=part.state=="owned"
	var blocked=part.state=="blocked"
	var tint=Color("#225352") if owned else (SLATE if blocked else Color("#254c64"))
	if selected:tint=Color("#59452a")
	var edge=GOLD if selected else (MINT if owned else EDGE)
	if b.is_hovered():
		tint=tint.lightened(.08)
		if not selected:edge=PAPER
	plate(b,Rect2(Vector2(0,5),b.size),INK,INK)
	plate(b,Rect2(Vector2.ZERO,b.size),tint,edge,4 if selected else 2)
	if n>=0:
		Art.draw(b,part.name,Rect2(41,9,121,94))
		b.draw_line(Vector2(13,157),Vector2(191,157),Color("#00000044"),2)
	if owned:check(b,Vector2(b.size.x-13,12),15)
	elif blocked or d.locked:lock(b,Vector2(b.size.x-20,21),MUTED)

func _status(part,owned:String) -> Array:
	match part.state:
		"owned":return [owned,MINT]
		"buy":return [u.money(part.price),GOLD]
	return [u.num(part.cost)+" PN",SKY if part.state=="research" else MUTED]

func _body_card():
	var b=area(self,Rect2(30,218,311,351),_select.bind(-1))
	tiles.append(b)
	b.draw.connect(_tile.bind(b,-1))
	text_line(b,lab_name(index),Rect2(11,10,289,58),39,PAPER,"center","marker")
	model=picture(b,item,Rect2(17,72,277,164))
	var status=_status(d.part,"Założone" if u.s.gear[slot]==index else "W garażu")
	text_line(b,status[0] if not d.locked else "Katalog Omega",Rect2(10,242,291,50),30,status[1],"center")
	text_line(b,"Własne PN    "+u.num(d.pn),Rect2(10,291,291,47),27,SKY,"center")
	if d.parent>=0:
		button(self,Rect2(31,595,310,55),"‹   "+lab_name(d.parent),u.open_research.bind(slot,d.parent),SLATE,26)
	button(self,Rect2(31,665,310,52),"Katalog",u.return_catalog.bind(slot,index),SLATE,25)

func _module(n:int):
	var part=d.nodes[n]
	var b=area(self,Rect2(403+270*(n%2),219+270*floori(n*.5),204,200),_select.bind(n))
	tiles.append(b)
	b.draw.connect(_tile.bind(b,n))
	var status=_status(part,"Zamontowano")
	text_line(b,ROMAN[part.tier],Rect2(9,4,53,35),23,PAPER)
	text_line(b,part.name,Rect2(6,94,192,37),30,PAPER,"center")
	text_line(b,part.effect,Rect2(6,126,192,30),23,MINT,"center")
	text_line(b,status[0],Rect2(8,159,188,38),24,status[1],"center")

func _successor(k:int,i:int):
	var next=data[i]
	var b=area(self,Rect2(943,219+k*270,204,200),u.open_research.bind(slot,i))
	b.draw.connect(func():
		plate(b,Rect2(Vector2.ZERO,b.size),SLATE.lightened(.12) if b.is_hovered() else SLATE,GOLD if b.is_hovered() else EDGE)
		if next.owned:check(b,Vector2(191,12),15)
		elif next.locked or next.part.state=="blocked":lock(b,Vector2(184,21),MUTED)
	)
	picture(b,parts[i],Rect2(11,18,182,92))
	text_line(b,lab_name(i),Rect2(7,111,190,42),27,PAPER,"center")
	var status=_status(next.part,"W garażu")
	text_line(b,status[0] if not next.locked else "Omega",Rect2(8,155,188,42),25,status[1],"center")

func _select(n:int):
	if chosen==n:return
	chosen=n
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
	_stats(with_part)
	_footer(n)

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
				caption="Poprzedni model"
				hint="Najpierw zbadaj moduły • "+lab_name(source)
				detail=data[source].nodes[0].name+"   →   "+data[source].nodes[1].name
				action=u.open_research.bind(slot,source)
			elif not d.owned:
				caption="Pokaż model"
				hint="Najpierw kup tę konstrukcję"
				detail=lab_name(index)
				action=_select.bind(-1)
			else:
				caption=d.nodes[n-1].name
				hint="Najpierw zbadaj poprzedni moduł"
				detail=caption+"   →   "+title
				action=_select.bind(n-1)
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
	if d.locked:
		caption="Sklep bonusowy"
		hint="Odblokuj katalog Omega"
		detail="Kup dostęp za punkty bonusowe."
		action=u.go.bind("bonus",9)
	text_line(panel,title,Rect2(41,759,439,59),45,PAPER,"left","marker")
	text_line(panel,effect,Rect2(42,818,438,58),32,MINT)
	text_line(panel,hint,Rect2(503,768,643,53),30,color)
	text_line(panel,detail,Rect2(503,821,643,48),27,WARN if detail.begins_with("Brakuje") else MUTED)
	var rect=Rect2(1179,776,389,86)
	if action.is_valid():button(panel,rect,caption,action,tint,37)
	else:text_line(panel,caption,rect,35,MINT if part.state=="owned" else MUTED,"center","marker")
