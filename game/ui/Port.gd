extends RefCounted

## Szyldy na przystani. Główna część każdego wiersza prowadzi do katalogu,
## a niebieska zakładka do modułów założonego modelu.
const UI=preload("res://ui/FarmUI.gd")
const World=preload("res://world/World.gd")
const Enemies=preload("res://enemies/Enemies.gd")
const Cards = preload("res://ui/ResearchCards.gd")
const Names=preload("res://ui/ResearchStyle.gd")
const INK=Color("#112636")
const SEA=Color("#145269")
const DEEP=Color("#0d3245")
const ICE=Color("#a1e5ef")
const MINT=Color("#7af0c6")
const PAPER=Color("#fff6dd")
const CORAL=Color("#fb6240")

static func compass(p:Control,c:Vector2):
	for pair in [[41,INK],[37,Color("#d98232")],[32,UI.HONEY],[28,INK],[25,PAPER]]:
		p.draw_circle(c,pair[0],pair[1],true,-1,true)
	for j in 8:
		var ray=Vector2.from_angle(PI*j/4.)
		p.draw_line(c+ray*19,c+ray*24,SEA,2.4,true)
	for side in [-1,1]:
		var north=Vector2(.42,-.91)*side
		var point=c+north*30
		var across=north.orthogonal()*9
		var shape=PackedVector2Array([c-across,point,c+across,c-across])
		p.draw_colored_polygon(shape,CORAL if side>0 else ICE)
		p.draw_colored_polygon(PackedVector2Array([c,point,c+across]),Color("#1a254649"))
		p.draw_polyline(shape,INK,2.6,true)
	p.draw_circle(c,5.,INK,true,-1,true)
	p.draw_circle(c,2.,UI.HONEY,true,-1,true)

static func header(root,u)->Label:
	var strip=UI.panel(root,Rect2(-7,-12,1614,101),DEEP,0,5,4)
	strip.draw.connect(func():
		for x in [393,1115]:
			strip.draw_line(Vector2(x,26),Vector2(x,83),Color("#376274"),3,true)
		strip.draw_line(Vector2(0,93),Vector2(1614,93),Color("#246d80"),3,true)
		compass(strip,Vector2(65,57))
	)
	UI.label(u,root,"Przystań",Rect2(109,2,172,78),51,PAPER,"marker","left")
	var flag=UI.panel(root,Rect2(296,21,80,40),UI.HONEY,7,3,2)
	flag.rotation_degrees=-4
	UI.label(u,flag,"AKT II",Rect2(0,0,80,41),25,INK,"marker")
	var links=[["Tryby lotu","modes","Seria, Klasyczny i Arcade"],["Kurnik","hub","Ekwipunek, sklep i multiplayer"],["Akty i baza","acts","Gwiazdki bazy   %d"%u.Acts.stars(u.s)]]
	for i in 3:
		var link=links[i]
		var b=UI.button(u,root,Rect2(405+233*i,12,216,58),u.go.bind(link[1]),link[0],33,UI.HONEY if i==2 and u.Acts.stars(u.s)>0 else ICE if i==1 else PAPER)
		root._hint(b,link[2])
	UI.label(u,root,"Dzień "+str(u.s.day),Rect2(1124,6,141,74),33,ICE)
	var coin=UI.panel(root,Rect2(1279,19,45,45),UI.HONEY,23,4,3)
	coin.draw.connect(func():
		coin.draw_circle(Vector2(22,22),13,Color("#ed9122"),true,-1,true)
		coin.draw_arc(Vector2(22,22),16,3.54,5.25,18,UI.LIGHT,3,true)
	)
	UI.label(u,coin,"$",Rect2(4,1,36,41),27,INK,"marker")
	var wallet=UI.label(u,root,u.num(u.s.cash),Rect2(1332,5,158,73),40,UI.HONEY,"marker")
	var cog=UI.button(u,root,Rect2(1506,2,83,83),u.go.bind("settings"),"",30,Color.TRANSPARENT)
	cog.draw.connect(root._cog.bind(cog))
	cog.mouse_entered.connect(cog.queue_redraw)
	cog.mouse_exited.connect(cog.queue_redraw)
	root._hint(cog,"Ustawienia i zapisy")
	return wallet

static func assembly(root,u):
	var board=UI.panel(root,Rect2(15,107,345,584),DEEP,19,5,7)
	UI.label(u,board,"Mój zestaw",Rect2(16,3,208,55),35,PAPER,"marker","left")
	UI.label(u,board,"Moduły",Rect2(239,4,95,52),23,ICE)
	for i in 4:
		var index=u.s.gear[i]
		var gear=u.gear(i)
		var data=Cards.page(u.s,i,index)
		var y=166+107*i
		var b=UI.button(u,root,Rect2(25,y,233,99),u.workshop._open_catalog.bind(u,i),"",28,PAPER)
		b.name="Part%d"%i
		if gear.art=="none":u.pic(b,Names.ICON[i],Rect2(11,14,66,68))
		else:u.gear_pic(b,gear,Rect2(9,15,78,59))
		UI.label(u,b,root.PARTS[i]+"  •  "+Names.ROMAN[data.tier],Rect2(85,7,137,33),22,SEA,"body","left")
		UI.label(u,b,u.workshop._name(u,gear),Rect2(85,36,136,35),25,INK,"body","left")
		for n in 9:
			var state=data.nodes[data.branches[floori(n/3.)][n%3]].state
			var tone=Color("#2ba580") if state=="owned" else Color("#ffb32f") if state=="buy" else Color("#ccbca1")
			UI.panel(b,Rect2(87+n*14+floori(n/3.)*4,76,11,8),tone,2,0,0)
		root._hint(b,"Zmień   •   "+u.workshop._name(u,gear)+"   •   "+gear.info)
		var lab=UI.button(u,root,Rect2(260,y,90,99),u.open_research.bind(i,index),"",29,SEA)
		lab.name="Lab%d"%i
		_mark_research(root,u,i,data)
		var mounted=data.nodes.filter(func(n):return n.state=="owned").size()
		UI.label(u,lab,"%d/9"%mounted,Rect2(5,5,80,52),35,PAPER,"marker")
		UI.label(u,lab,"%s PN"%u.num(data.pn),Rect2(7,51,76,38),22,ICE)
	var tree=UI.button(u,root,Rect2(25,602,325,78),u.open_tree.bind(0,u.s.gear[0]),"",31,UI.HONEY)
	tree.name="LabTree"
	tree.draw.connect(func():
		for y in [23,55]:
			tree.draw_polyline(PackedVector2Array([Vector2(27,39),Vector2(45,39),Vector2(45,y),Vector2(62,y)]),INK,4.,true)
			tree.draw_circle(Vector2(62,y),8,INK,true,-1,true)
			tree.draw_circle(Vector2(62,y),4,PAPER,true,-1,true)
		tree.draw_circle(Vector2(27,39),12,INK,true,-1,true)
		tree.draw_circle(Vector2(27,39),8,SEA,true,-1,true)
	)
	UI.label(u,tree,"Drzewko badań",Rect2(73,1,246,43),32,INK,"marker")
	UI.label(u,tree,"Wolne PN    "+u.num(u.s.lab.free),Rect2(73,39,246,32),23,DEEP)
	root._hint(tree,"Pokaż wszystkie konstrukcje i wymagane badania")
	_route(root,u)

static func update_research(root,u):
	for i in 4:
		_mark_research(root,u,i,Cards.page(u.s,i,u.s.gear[i]))

static func _mark_research(root,u,i:int,d:Dictionary):
	var b:Button=root.get_node("Lab%d"%i)
	var plan=d.nodes.any(func(n):return n.state=="research" and n.cost<=d.free+d.pn)
	var buy=d.nodes.any(func(n):return n.state=="buy" and n.price<=u.s.cash)
	var border=MINT if plan or buy else UI.INK
	b.add_theme_stylebox_override("normal",UI.plate(SEA,13,4,3,border))
	var help_text="Możesz kupić moduł" if buy else "Stać Cię na badanie" if plan else "Sprawdź wymagania"
	var hint=help_text+"   •   "+u.gear(i).name
	if root._hints.has(b):root._hints[b]=hint
	else:root._hint(b,hint)

static func _route(root,u):
	u.meta.refresh_day(u.s)
	var goal=World.POLAR_GOAL
	var name="Biegun"
	var best=u.s.polar
	for i in World.SOUTH_STOPS.size():
		if best<World.SOUTH_STOPS[i]:
			goal=World.SOUTH_STOPS[i]
			name=World.SOUTH_NAMES[i]
			break
	if u.s.boss_id>=0:
		var boss=Enemies.BOSSES[u.s.boss_id]
		goal=boss.x
		name=boss.name
	elif u.s.finished:name="Wolny lot"
	var b=UI.button(u,root,Rect2(1230,525,351,168),u.go.bind("expeditions"),"",30,DEEP)
	b.rotation_degrees=1.2
	UI.label(u,b,"Ekspedycje",Rect2(15,7,204,44),33,UI.HONEY,"marker","left")
	UI.label(u,b,"Dziś %d/3"%u.meta.completed(u.s),Rect2(218,11,116,39),25,MINT,"body","right")
	var objective=name if u.s.finished and u.s.boss_id<0 else name+"   •   "+u.num(goal)+" m"
	UI.label(u,b,objective,Rect2(14,48,319,37),26,PAPER,"body","left")
	UI.panel(b,Rect2(17,92,317,12),Color("#09232d"),6,0,0)
	var ratio=clampf(float(best)/goal,0.,1.)
	if ratio>0:UI.panel(b,Rect2(17,92,317*ratio,12),MINT,6,0,0)
	UI.label(u,b,"Rekord   "+u.num(best)+" m",Rect2(15,110,279,45),26,ICE,"body","left")
	UI.label(u,b,"›",Rect2(286,96,59,57),51,UI.HONEY)
	root._hint(b,"Trasa, zadania, kontrakty i polowania")
