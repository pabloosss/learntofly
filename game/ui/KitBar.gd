extends RefCounted

## Stały pasek w ekwipunku, skrzynkach i sklepie.
const UI=preload("res://ui/FarmUI.gd")
const Art=preload("res://ui/TreasureArt.gd")
const Loot=preload("res://progression/Loot.gd")
const INK=Color("#101e30")
const BLUE=Color("#183b52")
const SLATE=Color("#26516a")
const PALE=Color("#a8dcea")
const SEA=Color("#0d6769")
const MINT=Color("#79e8bd")
const GOLD=Color("#ffd755")
const PAPER=Color("#fff4d7")
const TABS=["Relikty","Garderoba","Skrzynki","Specjalne","Kolekcje","Piec","Sklep"]
const ORDER=[2,0,1,4,3,5,6]
const WIDTH=[231,184,199,181,185,134,157]

static func background(c):
	c.draw_rect(Rect2(0,0,1600,900),BLUE)
	for i in 12:
		var x=i*149.-80
		c.draw_rect(Rect2(x,89,145,820),Color("#143349") if i%2 else Color("#16394e"))
		c.draw_line(Vector2(x,90),Vector2(x,900),INK,4)
		c.draw_line(Vector2(x+4,90),Vector2(x+4,900),Color("#83b7be25"),3)
		for j in 3:
			var line=PackedVector2Array()
			for k in 27:
				line.append(Vector2(x+28+j*45+5*sin((k+i)*.67+j*3)+8*cos(.38*k-i),90+k*32))
			c.draw_polyline(line,Color("#081d3029"),2.8,true)
	c.draw_rect(Rect2(0,0,1600,99),INK)
	c.draw_rect(Rect2(0,94,1600,4),Color("#488597"))
	c.draw_rect(Rect2(0,99,1600,4),Color("#0b1629"))

static func navigate(u,tab):
	if tab==2:u.go("cargo")
	elif tab==6:u.go("shop")
	else:u.go("locker",tab)

static func header(u,c,tab:int):
	var label="‹  "+u.router.return_name(u)
	UI.button(u,c,Rect2(18,16,188,62),u.hub_back,label,31,PAPER)
	var x=225
	for i in ORDER.size():
		var key=ORDER[i]
		var w=WIDTH[i]
		var active=tab==key
		var b=UI.button(u,c,Rect2(x,9,w,78),navigate.bind(u,key),"",28,Color.TRANSPARENT)
		b.name="Tab%d"%key
		b.draw.connect(func():
			if active or b.is_hovered():
				var rect=Rect2(1,2,w-2,74)
				b.draw_style_box(UI.plate(Color("#26546a") if active else BLUE,13,0,0),rect)
				b.draw_line(Vector2(15,77),Vector2(w-15,77),GOLD if active else PALE,5,true)
			if not active:b.draw_line(Vector2(w+3,19),Vector2(w+3,58),Color("#345061"),2)
		)
		b.mouse_entered.connect(b.queue_redraw)
		b.mouse_exited.connect(b.queue_redraw)
		var inset=55
		match key:
			2:Art.icon(u,b,Loot.preferred_box(u.s),Rect2(6,12,56,52))
			0:Art.icon(u,b,"r42",Rect2(5,11,53,53))
			1:u.pic(b,"bird1",Rect2(6,12,50,51))
			3:Art.icon(u,b,"heart",Rect2(3,14,50,50))
			4:Art.icon(u,b,"rosette",Rect2(4,14,51,50))
			5:
				inset=48
				b.draw.connect(func():flame(b,Vector2(27,39),.72))
			6:
				UI.panel(b,Rect2(5,15,49,47),GOLD,12,0,0)
				u.pic(b,"shop",Rect2(9,18,41,41))
		var value=TABS[key]
		if key==2:value+="  ×%d"%u.s.chests
		UI.label(u,b,value,Rect2(inset,0,w-inset-8,76),32,GOLD if active else PAPER,"body")
		if active:
			b.mouse_filter=Control.MOUSE_FILTER_IGNORE
			b.mouse_default_cursor_shape=Control.CURSOR_ARROW
		x+=w+7

static func flame(c,p,scale_factor):
	c.draw_set_transform(p,0.,Vector2.ONE*scale_factor)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-1,30),Vector2(-21,17),Vector2(-23,-12),Vector2(-12,-2),Vector2(2,-32),Vector2(15,-7),Vector2(21,-13),Vector2(24,13),Vector2(15,24)]),Color("#ff6734"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(0,28),Vector2(-12,10),Vector2(3,-10),Vector2(4,5),Vector2(11,2),Vector2(13,16)]),GOLD)
	c.draw_set_transform(Vector2.ZERO)

static func corners(c:Control):
	for x in [21,c.size.x-21]:
		for y in [21,c.size.y-21]:
			var p=Vector2(x,y)
			c.draw_circle(p,8.5,INK,true,-1,true)
			c.draw_circle(p,5.8,Color("#cd8652"),true,-1,true)
			c.draw_circle(p-Vector2(1,2),4.5,Color("#ffe09c"),true,-1,true)
			c.draw_line(p-Vector2(3,3),p+Vector2(3,3),INK,2.1,true)
