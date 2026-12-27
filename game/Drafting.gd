extends RefCounted

# Detale blatu konstruktora. Powstają przy zmianie strony, poza pętlą lotu.
const INK=Color("#243a40")
const PALE=Color("#fff6d8")

static func quad(c,box,top,bottom):
	var p=box.position
	var e=box.end
	c.draw_polygon(PackedVector2Array([p,Vector2(e.x,p.y),e,Vector2(p.x,e.y)]),PackedColorArray([top,top,bottom,bottom]))

static func polygon(c,points,fill,edge=Color.TRANSPARENT,width=1.6):
	var path=PackedVector2Array()
	for i in range(0,points.size(),2):
		path.append(Vector2(points[i],points[i+1]))
	if fill.a>0:c.draw_colored_polygon(path,fill)
	if edge.a>0:
		path.append(path[0])
		c.draw_polyline(path,edge,width,true)

static func plank(c,rng,row):
	var top=row*151-22
	var tone=Color(["#b66536","#ac6035","#b97241","#b2683a","#b46e3e","#ab6036"][row])
	quad(c,Rect2(-72,top,1424,149),tone.lightened(.08),tone.darkened(.17))
	c.draw_rect(Rect2(-72,top-3,1424,5),Color("#482925"))
	c.draw_rect(Rect2(-72,top+2,1424,3),Color("#ffcc7e88"))
	c.draw_rect(Rect2(-72,top+145,1424,3),Color("#48292569"))
	var knot=Vector2([418,1203,190,1159,68,682][row],top+55+30*sin(row*5.7))
	for n in 24:
		var y=top+6+rng.randf()*133
		var left=rng.randf_range(-500,1030)
		var thread=PackedVector2Array()
		for j in 35:
			var x=left+22*j
			var d=(x-knot.x)/106
			var dy=y-knot.y
			var bow=signf(dy)*12*exp(-d*d-dy*dy/1375.0)
			thread.append(Vector2(x,y+bow+1.6*sin(x*.016+n)+.69*sin(x*.068)))
		c.draw_polyline(thread,Color("#4f221c28") if n%3 else Color("#ffda902c"),rng.randf_range(.8,2.4),true)
	for i in 4:
		c.draw_set_transform(knot,.017,Vector2(1,.34))
		c.draw_circle(Vector2.ZERO,14+13*i,Color("#642c2372"),i==0,-1.0 if i==0 else 1.9,true)
	c.draw_set_transform(Vector2.ZERO)
	for x in [29,1250]:
		var p=Vector2(x,top+73)
		c.draw_circle(p+Vector2(0,1.8),6,Color("#f6ac65"),true,-1,true)
		c.draw_circle(p,6,Color("#552e21"),true,-1,true)
		c.draw_circle(p-Vector2(1,1),4.4,Color("#9c7e66"),true,-1,true)
		c.draw_line(p-Vector2(3,2),p+Vector2(2,2),Color("#38272b"),1.7,true)

static func pencil(c,p,angle):
	c.draw_set_transform(p,angle)
	var border=Color("#57322d")
	polygon(c,[-18,7,17,-4,300,-4,302,18,20,19],Color("#36190f66"))
	polygon(c,[-22,0,10,-10,292,-10,295,-7,295,8,292,11,10,11],Color("#ffd187"),border,2)
	polygon(c,[-22,0,-10,-4,-10,4],INK)
	polygon(c,[10,-10,263,-10,263,11,10,11,14,6,9,1,13,-4],Color("#e99522"))
	polygon(c,[10,-10,263,-10,263,-5,13,-4],Color("#ffdd71"))
	polygon(c,[14,6,263,5,263,11,10,11],Color("#b55122"))
	c.draw_rect(Rect2(266,-9,25,19),Color("#df6556"))
	quad(c,Rect2(251,-10,22,21),Color("#ffefce"),Color("#567171"))
	for x in [251,255,269,273]:
		c.draw_line(Vector2(x,-10),Vector2(x,11),border,1.3,true)
	c.draw_set_transform(Vector2.ZERO)

static func ruler(c,p,angle):
	c.draw_set_transform(p,angle)
	c.draw_rect(Rect2(4,8,534,48),Color("#341c1466"))
	quad(c,Rect2(0,0,534,48),Color("#ffdf92"),Color("#dfa14d"))
	c.draw_rect(Rect2(0,0,534,48),Color("#6f3a24"),false,2,true)
	c.draw_rect(Rect2(2,2,529,3),Color("#ffeec1"))
	for i in range(1,53):
		var length=19 if i%5==0 else 10
		c.draw_line(Vector2(i*10,48),Vector2(i*10,48-length),Color("#773e27"),1.7,true)
	c.draw_circle(Vector2(24,16),7,Color("#7a3a22"),true,-1,true)
	c.draw_set_transform(Vector2.ZERO)

static func table(c,screen):
	var rng=RandomNumberGenerator.new()
	rng.seed=1234
	for row in 6:plank(c,rng,row)
	# Patyna ciemnieje przy krawędzi. W środku zostaje ciepłe światło.
	for i in 11:
		c.draw_rect(Rect2(-72+i*7,i*7,1424-14*i,800-14*i),Color("#40181409"),false,14)
	if screen in ["intro","ending","archive","ready","catalog","results"]:
		c.draw_set_transform(Vector2(-35,470),-.24)
		quad(c,Rect2(-80,-5,463,509),Color("#246382"),Color("#184560"))
		graph(c,Rect2(-78,-4,461,505),Color("#d3faff30"),22)
		c.draw_rect(Rect2(-50,16,417,463),Color("#efffff87"),false,2)
		for radius in [83,95,145]:
			c.draw_arc(Vector2(108,105),radius,0,TAU,55,Color("#f6ffff85"),2,true)
		c.draw_set_transform(Vector2.ZERO)
		ruler(c,Vector2(-45,41 if screen!="ready" else 156),-.121)
		pencil(c,Vector2(1199,743),-1.42)
	if screen=="work":
		pencil(c,Vector2(1214,779),-1.40)

static func graph(c,box,ink,span):
	for x in range(int(box.position.x)+span,int(box.end.x),span):
		c.draw_line(Vector2(x,box.position.y),Vector2(x,box.end.y),ink,1,true)
	for y in range(int(box.position.y)+span,int(box.end.y),span):
		c.draw_line(Vector2(box.position.x,y),Vector2(box.end.x,y),ink,1,true)

static func panel(c,w,h,kind):
	if kind=="book":
		for i in range(3,-1,-1):
			c.draw_rect(Rect2(-i*3,2+i*3,w+i*6,h+7*i),Color("#184a54") if i==3 else Color("#f0e2bc"))
			c.draw_rect(Rect2(-i*3,2+i*3,w+i*6,h+7*i),Color("#6e5441"),false,1.6,true)
	elif kind=="grid":
		c.draw_rect(Rect2(-10,-5,w+20,h+16),Color("#593b35"))
		c.draw_rect(Rect2(-7,-3,w+14,h+11),Color("#c87937"))
		c.draw_rect(Rect2(-5,-1,w+10,h+7),Color("#a76131"))
		c.draw_rect(Rect2(4,8,w,h),Color("#ead6aa"))

static func binding(c,w,h):
	for i in range(24):
		var x=w/2-2*i
		c.draw_rect(Rect2(x-2,2,2,h-4),Color(.20,.15,.08,.23*pow(1-i/24.0,2)))
		c.draw_rect(Rect2(w-x,2,2,h-4),Color(.27,.18,.11,.14*pow(1-i/24.0,2)))
	c.draw_line(Vector2(w/2,1),Vector2(w/2,h-1),Color("#74614fa1"),2)
	c.draw_line(Vector2(w/2+3,1),Vector2(w/2+3,h-1),Color.WHITE,1)
	for y in range(40,int(h-1),62):
		for d in [-12,11]:
			var p=Vector2(w/2+d,y+2)
			c.draw_circle(p,4.7,Color("#947b58"),true,-1,true)
			c.draw_circle(p,3.8,Color("#453b36"),true,-1,true)
		c.draw_arc(Vector2(w/2,y+5),12.8,-2.97,-.21,17,Color("#3c352f"),6,true)
		c.draw_arc(Vector2(w/2,y+4),12.8,-2.97,-.21,17,Color("#e79532"),3,true)
		c.draw_arc(Vector2(w/2,y+3),12.8,-2.50,-1.47,9,Color("#ffe1a3"),1.8,true)

static func backing(c,w,h,style):
	match style:
		"tape":
			c.draw_set_transform(Vector2(w*.5,4),-.046)
			polygon(c,[-85,-17,-81,-14,-78,-17,80,-17,77,-10,83,-4,78,2,82,9,76,15,79,18,-82,18,-79,11,-83,5,-79,-2,-83,-7],Color("#e9c987b8"),Color("#d3ae6e9a"),1)
			for i in [-14,3,6,14]:
				c.draw_line(Vector2(-78,i),Vector2(76,i+1),Color("#fffbd359"),1,true)
		"pin":
			var p=Vector2(w*.51,18)
			for i in [3,2,1,0]:
				c.draw_circle(p+Vector2(3+i,5+i),14,Color("#3921172c"),true,-1,true)
			c.draw_circle(p,14,Color("#742625"),true,-1,true)
			c.draw_circle(p-Vector2(0,2),12,Color("#d43a31"),true,-1,true)
			c.draw_circle(p-Vector2(2,5),9,Color("#fa5b42"),true,-1,true)
			c.draw_circle(p-Vector2(5,7),4,Color("#fff0bf"),true,-1,true)
		"clip":
			c.draw_set_transform(Vector2(w*.5,0))
			c.draw_arc(Vector2(0,-16),18,PI,TAU,22,INK,7,true)
			c.draw_arc(Vector2(0,-16),18,PI,TAU,22,Color("#d4dfd9"),3,true)
			c.draw_rect(Rect2(-65,-14,136,46),Color("#5e422c3e"))
			c.draw_rect(Rect2(-68,-18,136,44),INK)
			quad(c,Rect2(-65,-15,130,38),Color("#d5e0dc"),Color("#546b72"))
			c.draw_rect(Rect2(-65,-12,130,3),Color("#fffdf0"))
			for dx in [-55,55]:
				c.draw_circle(Vector2(dx,3),5,INK,true,-1,true)
				c.draw_circle(Vector2(dx,2),3.7,Color("#f4cd74"),true,-1,true)
			c.draw_rect(Rect2(-66,16,132,7),Color("#293d43"))
	c.draw_set_transform(Vector2.ZERO)

# Plansza pod modelem. Położenie kresek pomiarowych nie zależy od rozmiaru przedmiotu.
static func plate(c,r,fill,large=false):
	var p=r.position
	var e=r.end
	quad(c,r,fill.lightened(.20),fill)
	graph(c,r,Color("#32688226"),22 if large else 16)
	var edge=Color("#2a596966")
	c.draw_rect(r,edge,false,1.3,true)
	for x in [p.x+8,e.x-8]:
		for y in [p.y+8,e.y-8]:
			var corner=Vector2(x,y)
			c.draw_line(corner-Vector2(4,0),corner+Vector2(4,0),edge,1.3,true)
			c.draw_line(corner-Vector2(0,4),corner+Vector2(0,4),edge,1.3,true)
	if not large:return
	for x in [p.x+25,e.x-25]:
		c.draw_line(Vector2(x,p.y+4),Vector2(x,p.y+23),edge,1.3,true)
		c.draw_line(Vector2(x,e.y-4),Vector2(x,e.y-23),edge,1.3,true)
		for y in [p.y+14,e.y-14]:
			c.draw_line(Vector2(x-4,y+3),Vector2(x+4,y-3),edge,1.3,true)
	for y in [p.y+14,e.y-14]:
		c.draw_line(Vector2(p.x+19,y),Vector2(e.x-19,y),edge,1.3,true)

static func workpad(c):
	# Papier milimetrowy na lewym marginesie zeszytu.
	graph(c,Rect2(92,106,842,766),Color("#4687a214"),24)
	c.draw_line(Vector2(133,90),Vector2(133,864),Color("#d3645758"),1.7,true)
	c.draw_line(Vector2(137,90),Vector2(137,864),Color("#d3645730"),1.0,true)
	for y in range(149,802,75):
		var p=Vector2(115,y)
		c.draw_circle(p+Vector2(1,1),10,Color("#b09d7c"),true,-1,true)
		c.draw_circle(p,8.5,Color("#554639"),true,-1,true)
		c.draw_line(p-Vector2(32,-2),p,Color("#3b4346"),10,true)
		c.draw_line(p-Vector2(32,-2),p,Color("#d89d4a"),6.5,true)
		c.draw_line(p-Vector2(32,0),p-Vector2(1,2),Color("#fff6c1"),2,true)
	c.draw_set_transform(Vector2(704,118),.018)
	polygon(c,[-8,2,200,0,202,99,188,111,0,107],Color("#72582e30"))
	polygon(c,[-7,-1,205,-4,207,93,191,105,1,100],Color("#d5e7cc"),Color("#7fa58e"),1.6)
	c.draw_rect(Rect2(1,4,198,88),Color("#6f9c873e"),false,1,true)
	c.draw_set_transform(Vector2.ZERO)
