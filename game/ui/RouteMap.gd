extends Control

## Mapa wyprawy wspólna dla zakładki Wyprawa i wyników lotu. Przystanki leżą
## w równych odstępach, a postęp liczymy osobno na każdym odcinku.
const UI = preload("res://ui/FarmUI.gd")
const Draft = preload("res://ui/Drafting.gd")
const World = preload("res://world/World.gd")
const Route = preload("res://ui/Route.gd")
const Enemies = preload("res://enemies/Enemies.gd")
const DEEP = Color("#0d3245")
const ICE = Color("#9de8ef")
const STAMPS = [4,5,0,1,6,3]
const LINE_Y = 176.
var u
var polar := false
var measured := 0.
var names := []
var c: Control # Płótno krajobrazu.
var meters := []
var points: Array[Vector2] = []
var rivals := []
var next_stop := 1

func setup(game, distance: float, caption: String, choose := Callable(), empty := false) -> void:
	u = game
	polar = u.s.act==2
	measured = distance
	size = Vector2(1530,278)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if polar:
		names = ["Oaza"]+World.SOUTH_NAMES
		meters = [0]+World.SOUTH_STOPS
		var boss = u.meta.boss(u)
		if boss.is_empty() and not empty:rivals = Enemies.POLAR
		if not boss.is_empty():
			# Cel polowania znajduje się 600 m w głąb krainy.
			names.resize(3+u.s.boss_id)
			meters.resize(names.size())
			names[-1] = boss.name
			meters[-1] = boss.x
		for i in names.size():points.append(Vector2(108.+1314.*i/(names.size()-1),143.))
	else:
		names = ["Farma"]
		meters = [0]
		for foe in ([] if empty else u.foes):
			names.append(foe.name)
			meters.append(foe.x)
		names.append("Oaza")
		meters.append(World.OASIS)
		for i in names.size():points.append(Vector2(74.+1370.*i/(names.size()-1),118.))
	while next_stop<meters.size()-1 and measured>=meters[next_stop]:next_stop += 1
	# Krajobraz jest przycięty do ramki.
	var scene = Control.new()
	scene.position = Vector2(4,4)
	scene.size = size-Vector2(8,8)
	scene.clip_contents = true
	scene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scene)
	var land = Control.new()
	land.position = -scene.position
	land.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene.add_child(land)
	land.draw.connect(_land.bind(land))
	_marks(choose)
	_pin(caption)

func _progress() -> Vector2:
	return _between(next_stop,measured)

func _between(stop: int, m: float) -> Vector2:
	var part = clampf(inverse_lerp(meters[stop-1],meters[stop],m),0.,1.)
	return points[stop-1].lerp(points[stop],part)

func _marks(choose: Callable) -> void:
	var line = Control.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(line)
	var y = 143. if polar else LINE_Y
	line.draw.connect(func():
		var a = Vector2(points[0].x,y)
		var b = Vector2(points[-1].x,y)
		line.draw_line(a,b,UI.INK,14,true)
		line.draw_dashed_line(a,b,UI.PAPER,5,11,true,true)
		if _progress().x>a.x:line.draw_line(a,Vector2(_progress().x,y),UI.HONEY,8,true)
		for i in range(0 if polar else points.size()-1,points.size()):
			if polar or i:
				line.draw_circle(points[i],41,UI.INK,true,-1,true)
				line.draw_circle(points[i],37,UI.HONEY if (measured>=meters[i] if polar else u.s.oasis_done) else UI.PAPER,true,-1,true)
				line.draw_set_transform(points[i],0.,Vector2.ONE*1.09)
				stamp(line,STAMPS[i if polar else 0])
				line.draw_set_transform(Vector2.ZERO)
	)
	for i in points.size():
		var last = i==points.size()-1
		if not polar:
			if i==0:continue
			if not last:_foe(i-1,u.foes[i-1],points[i]-Vector2(0,5),57,choose)
		var known = polar or last or Route.known(u.s,i-1)
		var done = measured>=meters[i] if polar else (u.s.oasis_done if last else i-1<u.s.cleared)
		var x = points[i].x-(108 if polar else 78)
		var w = 216 if polar else 156
		var tint = UI.HONEY if done else UI.PAPER
		var title = UI.label(u,self,names[i] if known else "?",Rect2(x,190,w,40),30 if polar else 26,tint,"marker" if polar else "body")
		if done and not polar:
			var text = title.get_theme_font("font").get_string_size(title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,title.get_theme_font_size("font_size")).x
			UI.tick(self,Vector2(points[i].x-text*.5-20,203),14,UI.BUY)
		UI.label(u,self,u.num(meters[i])+" m",Rect2(x,226,w,38),24,ICE)

	# W Akcie II przeciwnicy stoją między przystankami, w skali odcinka.
	for k in rivals.size():
		var stop = 1
		while meters[stop]<rivals[k].x:stop += 1
		_foe(k,rivals[k],_between(stop,rivals[k].x),35,choose)

func _foe(k: int, foe: Dictionary, at: Vector2, r: float, choose: Callable) -> void:
	var known = Route.known(u.s,k)
	var beaten = Route.EnemyRoster.beaten(u.s)
	var here = k==beaten and (polar or not u.s.oasis_done)
	var disc = UI.button(u,self,Rect2(at.x-r,at.y-r,r*2,r*2),choose.bind(k) if choose.is_valid() else func():pass,"",20,Color.TRANSPARENT)
	disc.name = "Foe%d"%k
	disc.accessibility_name = foe.name if known else "Nieznany cel"
	if not choose.is_valid():disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:disc.set_meta("pick",choose.bind(k))
	if here:disc.set_meta("nav_start",true)
	disc.draw.connect(func():
		var mid = Vector2(r,r)
		disc.draw_circle(mid,r-2,UI.INK,true,-1,true)
		disc.draw_circle(mid,r*.88,UI.RED if here else UI.HONEY if disc.is_hovered() else UI.PAPER,true,-1,true)
		disc.draw_circle(mid,r*.77,Color("#fff6dd") if known else Color("#dccaa6"),true,-1,true)
	)
	disc.mouse_entered.connect(disc.queue_redraw)
	disc.mouse_exited.connect(disc.queue_redraw)
	var face = u.pic(disc,"foe%d"%foe.index,Rect2(r-r*.65,r-r*.754,r*1.3,r*1.44))
	if polar and k<beaten:UI.tick(self,at+Vector2(r*.72,-r*.72),12,UI.BUY)
	if k<beaten:face.modulate = Color("#ffffff8a")
	elif not known:face.modulate = Color("#6f604f")

func _pin(caption: String) -> void:
	var at = _progress()
	if not polar:at.y = LINE_Y
	var pin = Node2D.new()
	pin.position = at
	add_child(pin)
	if polar:
		pin.draw.connect(func():
			Draft.polygon(pin,[-13,-58,13,-58,0,-35],UI.RED,UI.INK,4)
			pin.draw_circle(Vector2(0,-75),27,UI.INK,true,-1,true)
			pin.draw_circle(Vector2(0,-75),23,UI.RED,true,-1,true)
			Draft.polygon(pin,[-16,-78,16,-88,7,-63,-4,-70,-9,-66,-9,-73],UI.PAPER,UI.INK,1.9)
			pin.draw_line(Vector2(-9,-73),Vector2(15,-87),UI.INK,1.8,true)
		)
	else:
		pin.draw.connect(func():
			pin.draw_circle(Vector2.ZERO,15,UI.INK,true,-1,true)
			pin.draw_circle(Vector2.ZERO,11,UI.RED,true,-1,true)
			Draft.polygon(pin,[-7,-1,7,-6,3,6,-2,2],UI.PAPER,UI.INK,1.2)
		)
	if u.s.motion:
		pin.scale = Vector2.ONE*.6
		pin.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(pin,"scale",Vector2.ONE,.4)
	var slip = UI.panel(self,Rect2(1165 if at.x<1080 else 24,12,342,46),UI.PAPER,12,4,2)
	UI.label(u,slip,caption,Rect2(6,-1,330,44),28,UI.INK,"marker")

func _draw() -> void:
	draw_style_box(UI.plate(UI.INK,8,6,6),Rect2(Vector2.ZERO,size))

func _land(canvas: Control) -> void:
	c = canvas
	if polar:_sea()
	else:_farm()
	c.draw_rect(Rect2(0,186,size.x,size.y-186),DEEP if polar else Color("#4a2a2c"))
	c.draw_line(Vector2(0,186),Vector2(size.x,186),ICE if polar else Color("#d8904a"),3,true)
	c.draw_rect(Rect2(3,3,size.x-6,size.y-6),UI.INK,false,6)

func _cloud(x: float, y: float) -> void:
	for p in [Vector3(-32,6,11),Vector3(-11,0,17),Vector3(10,4,14),Vector3(26,9,9)]:
		c.draw_circle(Vector2(x+p.x,y+p.y),p.z,Color("#eefafa"),true,-1,true)
	c.draw_line(Vector2(x-60,y+16),Vector2(x+53,y+16),Color("#eefafa"),5,true)

# Kadr zaczyna się przy stodole, prowadzi nad pastwiskiem i morzem do oazy.
func _farm() -> void:
	Draft.quad(c,Rect2(5,5,1520,185),Color("#74c8ee"),Color("#e3f3d8"))
	c.draw_circle(Vector2(1394,46),30,Color("#fff3b0"),true,-1,true)
	for j in 7:_cloud(150+j*207,30+17*sin(j*2.83))
	for i in 9:
		var x = 40.+i*108.
		Draft.polygon(c,[x-130,190,x-86,137,x-20,113+9*sin(i*2.1),x+52,133,x+120,190],Color("#8cc65c") if i%2 else Color("#79b850"))
	Draft.polygon(c,[5,190,5,152,190,160,420,149,700,163,948,156,1010,190],Color("#5ea23f"))
	Draft.quad(c,Rect2(935,150,410,42),Color("#3ea6c8"),Color("#1c7da0"))
	for i in 9:
		var x = 960.+i*42.
		c.draw_line(Vector2(x,162+8*(i%3)),Vector2(x+20,162+8*(i%3)),Color("#eaffff8a"),3,true)
	Draft.polygon(c,[900,190,932,157,985,152,1012,190],Color("#e7c274"))
	Draft.polygon(c,[1283,190,1320,160,1400,149,1525,152,1525,190],Color("#f3cf80"))
	# Stodoła przy starcie.
	Draft.polygon(c,[18,166,18,120,42,96,66,120,66,166],Color("#c23b34"),UI.INK,3)
	Draft.polygon(c,[31,166,31,136,53,136,53,166],Color("#fff1d2"),UI.INK,2.4)
	Draft.polygon(c,[12,122,42,91,72,122,67,126,42,101,17,126],Color("#7a2830"),UI.INK,2.4)
	for i in 14:
		var x = 118.+i*57.
		c.draw_line(Vector2(x,166),Vector2(x,183),Color("#9a5a2c"),6,true)
		c.draw_line(Vector2(x,172),Vector2(x+57,171),Color("#c77d3f"),4,true)

# Przekrój trasy od słonecznej laguny do pól lodowych.
func _sea() -> void:
	var shift = Vector2(-35,0)
	c.draw_set_transform(shift)
	Draft.quad(c,Rect2(35,0,1530,278),Color("#319fbb"),Color("#b2eeef"))
	c.draw_polygon(PackedVector2Array([Vector2(35,0),Vector2(965,0),Vector2(965,163),Vector2(35,163)]),
		PackedColorArray([Color("#ffc984"),Color("#ffd38b00"),Color("#ffd38b00"),Color("#fff2ac")]))
	c.draw_circle(Vector2(141,90),62,Color("#fff0b442"),true,-1,true)
	c.draw_circle(Vector2(141,90),49,Color("#fff9d6"),true,-1,true)
	for j in 7:
		var x=211+j*179
		var y=35+25*sin(j*2.83)
		for p in [Vector3(-32,6,11),Vector3(-11,0,17),Vector3(10,4,14),Vector3(26,9,9)]:
			c.draw_circle(Vector2(x+p.x,y+p.y),p.z,Color("#eefafa"),true,-1,true)
		c.draw_line(Vector2(x-60,y+16),Vector2(x+53,y+16),Color("#eefafa"),5,true)
	for i in 12:
		var x=602.+i*77.
		var h=(40.+56.*absf(sin(i*1.72)))*minf(1.,.51+i*.093)
		var y=148.-h
		Draft.polygon(c,[x-105,160,x-23,y+25,x,y,x+13,y+17,x+23,y+19,x+105,160],Color("#689eb7"))
		Draft.polygon(c,[x-98,158,x,y,x-5,y+29,x-21,y+35,x-18,y+53,x-40,158],Color("#beebed"))
		Draft.polygon(c,[x-36,y+41,x,y,x+15,y+17,x+23,y+19,x+31,y+31,x+13,y+26,x+12,y+40,x-4,y+22,x-18,y+39,x-19,y+28],Color("#fcfffa"))
	Draft.quad(c,Rect2(35,138,1530,137),Color("#3298b3"),Color("#12768e"))
	Draft.polygon(c,[35,91,92,115,137,123,233,128,302,147,165,161,35,156],Color("#ffe092"),Color("#cc8440"),3.)
	for j in 2:
		var x=73.+135.*j
		c.draw_line(Vector2(x,134),Vector2(x-6,70),Color("#874127"),9,true)
		c.draw_set_transform(shift+Vector2(x-6,69),.23*j-.08,Vector2.ONE*(1.-j*.26))
		Draft.polygon(c,[-44,14,-33,-6,-12,-12,-23,-29,-10,-24,0,-13,22,-24,38,-13,16,-11,41,0,46,19,21,6,6,2,9,25,-10,2,-27,4],Color("#84c862"),Color("#226352"),3.)
		c.draw_set_transform(shift)
	for j in 10:
		var x=608.+94.*j
		var y=150.-12.*sin(4.4*j)
		Draft.polygon(c,[x-45,y,x+36,y-14,x+31,y+7,x-16,y+11],Color("#6ccce7"))
		Draft.polygon(c,[x-45,y,x-14,y-13,x+17,y-18,x+36,y-14,x+18,y-6,x-13,y+1],Color("#eafefd"))
	for i in 31:
		var x=61+fposmod(i*219.,1452.)
		var y=148+14*(i%4)
		c.draw_line(Vector2(x,y),Vector2(x+23+i%17,y),Color("#edffff62"),3,true)
	c.draw_set_transform(Vector2.ZERO)

# Pieczątki przystanków Aktu II.
static func stamp(c, i: int) -> void:
	var edge = Color("#283c48")
	var sky = ["#80c5df", "#c5e1ed", "#a9e5ff", "#b9dbe6", "#ffebad", "#97d4ee", "#b4d7ff"]
	c.draw_circle(Vector2(1, 3), 29, Color("#24334735"), true, -1, true)
	c.draw_circle(Vector2.ZERO, 29, Color("#fff9dd"), true, -1, true)
	c.draw_circle(Vector2.ZERO, 29, edge, false, 2.4, true)
	c.draw_circle(Vector2.ZERO, 25, Color(sky[i]), true, -1, true)
	match i:
		0:
			for a in [Vector2(-7,6), Vector2(9,-10)]:
				var x=a.x
				var y=a.y
				Draft.polygon(c,[x-13,y,x-5,y-7,x+9,y-5,x+13,y+1,x+6,y+8,x-9,y+7],Color("#89d8ee"),edge,2)
				Draft.polygon(c,[x-13,y,x-5,y-7,x+9,y-5,x+13,y+1,x+4,y+3,x-8,y+3],Color.WHITE,edge,1)
		1:
			Draft.polygon(c,[-21,9,-14,-13,-6,-10,-1,8,7,-11,15,-18,22,10],Color("#4c7b91"),edge,2)
			Draft.polygon(c,[-21,7,-10,5,9,7,21,6,14,16,-13,15],Color("#2687b4"),edge,2)
			c.draw_line(Vector2(-4,10),Vector2(12,10),Color.WHITE,2,true)
		3:
			Draft.polygon(c,[-19,11,0,7,20,11,9,17,-12,16],Color.WHITE,edge,2)
			c.draw_line(Vector2(-6,13),Vector2(-6,-19),edge,3,true)
			Draft.polygon(c,[-6,-18,17,-12,-6,-4],Color("#f6513d"),edge,2)
		4:
			Draft.polygon(c, [-18,13, -8,8, 7,7, 18,13, 11,17, -11,17], Color("#5dc8dc"), edge, 2)
			Draft.polygon(c, [-5,11, -2,-1, 5,-10, 4,-2, 1,11], Color("#ce8050"), edge, 2)
			Draft.polygon(c, [4,-8, -16,-5, -12,-11, -4,-14, 4,-10, 13,-15, 20,-8, 12,-9, 18,-4, 17,2], Color("#64bc4d"), edge, 2)
		5:
			Draft.polygon(c, [-22,7, -13,5, -4,-10, 6,-16, 15,-13, 20,-6, 12,-7, 7,-1, 13,6, 21,7, 12,15, -12,15], Color("#269ccd"), edge, 2)
			Draft.polygon(c, [-10,4, -2,-9, 6,-13, 13,-11, 6,-8, 1,-3, -1,4, -4,1], Color.WHITE)
			c.draw_line(Vector2(-7,10), Vector2(9,10), Color("#80e7ee"), 3, true)
		6:
			Draft.polygon(c, [-20,12, -7,-16, 2,0, 10,-9, 21,12], Color.WHITE, edge, 2.4)
			Draft.polygon(c, [-7,-11, -8,10, 15,10, 10,-5, 2,4], Color("#65b5ee"))
			c.draw_line(Vector2(-13,16), Vector2(12,16), Color("#3988b3"), 3, true)

