extends RefCounted

## Części z warsztatu nad zatoką. Współrzędne są zgodne z atlasem 440 × 260.
const INK = Color("#25313b")
const FOAM = Color("#fff4d2")
const GOLD = Color("#ffb638")
const HOT = Color("#f7523d")
const SEA = Color("#16b4b1")
const DEEP = Color("#176b7e")
const ICE = Color("#affced")
const STEEL = Color("#8baeba")

# Rysujemy w lokalnej ramce, bez kasowania obrotu i powiększenia pilota.
class Brush:
	var c: CanvasItem
	var origin: Vector2
	var k: Vector2

	func points(data: Array) -> PackedVector2Array:
		var result := PackedVector2Array()
		result.resize(data.size()/2)
		for i in result.size():
			result[i] = origin + Vector2(data[i*2],data[i*2+1])*k
		return result

	func poly(data: Array, fill: Color, width := 0.0) -> void:
		var p := points(data)
		c.draw_colored_polygon(p,fill)
		if width > 0:
			p.append(p[0])
			c.draw_polyline(p,INK,k.x*width,true)

	func line(data: Array, color: Color, width: float) -> void:
		c.draw_polyline(points(data),color,k.x*width,true)

	func dot(x: float, y: float, radius: float, fill: Color) -> void:
		c.draw_circle(origin+Vector2(x,y)*k,radius*k.x,fill,true,-1,true)

static func paint(c,id:String,r:Rect2,t:float) -> void:
	var b := Brush.new()
	b.c = c
	b.k = r.size / Vector2(440,260)
	b.origin = r.position
	var wave := sin(6.0*t) if t >= 0 else 0.0
	match id:
		"plank": _surf(b,wave)
		"napkin": _palm(b,wave)
		"cola": _jet(b,wave)
		"cornbag": _net(b,wave)

static func _surf(b:Brush,w:float) -> void:
	# Płozy zahaczają o krawędzie deski. Góra pokładu jest na y=165.
	for x in [80,257]:
		b.poly([x+17,189,x+44,189,x+38,214,x+71,214,x+76,187,x+93,187,x+95,213,x+117,209,x+128,200,x+125,216,x+110,225,x,225,x-8,216,x+20,215],STEEL,6)
		b.poly([x+22,197,x+39,197,x+38,211,x+25,206],DEEP)
		b.poly([x+77,197,x+91,197,x+91,206,x+75,203],DEEP)
		b.line([x+2,219,x+99,219,x+115,216],FOAM,3)
	b.poly([30,141+w*10,49,139+w*6,63,149,77,145,86,158,56,162,28,155+w*10,38,151+w*9],HOT,4)
	b.poly([19,154,77,145,290,146,350,137,401,108,421,109,410,142,380,177,338,191,279,197,75,197,44,183],SEA,6)
	b.poly([42,175,185,184,317,178,368,162,404,138,378,173,335,187,276,193,78,193],DEEP)
	b.poly([26,155,79,148,290,149,350,140,402,111,414,112,392,131,351,150,290,163,66,163],FOAM)
	b.poly([73,157,92,151,284,151,361,139,337,151,279,161,96,161],Color("#e0c393"))
	b.line([72,164,293,164,354,151],INK,4)
	b.poly([348,158,393,136,412,117,405,138,379,161,343,176],Color("#58ebce"))
	b.line([364,151,394,136,406,123],FOAM,4)
	b.line([108,169,143,169],ICE,3)
	b.poly([286,180,300,163,325,157,332,136,343,133,335,155,356,148,316,185],GOLD,3)
	b.poly([284,183,300,158,307,142,321,140,304,182],HOT,3)
	b.poly([105,183,125,179,143,166,157,163,172,168,155,169,150,176,158,182,193,184,174,188,144,184,138,177,126,185],ICE)
	b.poly([47,130,54,126,92,172,83,180],GOLD,4)
	_shell(b,89,181,.46,HOT)
	if b.k.x>.55:
		b.poly([371,171,395,149,378,171,336,187],Color("#104658"))
		for point in [Vector2(186,170),Vector2(195,176),Vector2(207,169)]:
			b.dot(point.x,point.y,3,ICE)
		b.line([167,192,226,191,253,189],SEA,2.4)

static func _palm(b:Brush,w:float) -> void:
	var tip := 125 + 11*w
	b.poly([83,125,173,103,333,112,372,136,278,176,163,176],Color("#176455"),5)
	b.poly([20,tip,54,89,101,68,124,83,117,61,163,46,242,40,265,54,263,40,309,47,359,65,344,77,372,73,421,112,386,138,335,154,313,129,318,156,246,164,223,135,222,162,157,157,169,131,144,154,87,143,114,119,70,139],Color("#66bb3a"),6)
	b.poly([29,tip-3,58,92,102,72,126,86,121,63,168,49,240,44,268,59,266,44,304,50,354,66,334,79,370,76,411,109,301,92,202,99,107,117],Color("#afd943"))
	b.poly([28,tip,197,97,304,88,410,111,335,126,311,118,290,148,235,130,203,146,149,127,99,131],Color("#38983c"))
	# Każdy odcinek liścia ma własną fałdę i ciepłą krawędź od słońca.
	b.poly([35,tip-5,58,93,100,73,71,94,66,103],Color("#d6ef60"))
	b.poly([132,84,124,65,167,50,239,44,180,57],Color("#e0ef68"))
	b.poly([144,100,129,75,160,91,178,94,161,96],Color("#81bd36"))
	b.poly([210,94,172,66,198,62,256,89],Color("#82c137"))
	b.poly([276,89,255,57,299,83,320,92],Color("#78ba32"))
	b.poly([341,96,336,83,369,77,400,102,372,89],Color("#dfef61"))
	b.poly([32,tip+2,91,132,107,124,87,136,69,136],Color("#8fd646"))
	b.poly([172,137,219,154,219,159,161,154],Color("#85d344"))
	b.poly([247,158,282,150,308,138,311,153],Color("#9ddf47"))
	b.poly([324,116,407,112,386,132,352,140,374,130,350,125],Color("#247247"))
	if b.k.x>.55:
		for spot in [Vector3(178,79,5),Vector3(185,86,2.5),Vector3(173,88,2),Vector3(268,71,4),Vector3(278,76,2)]:
			b.dot(spot.x,spot.y,spot.z,Color("#6caf36"))
		b.line([76,102,88,92,108,85],Color("#eff692"),4)
		b.line([289,52,312,57,322,62],Color("#f8ffaf"),3)
		b.line([242,135,255,141],Color("#21753e"),3)
	b.line([62,tip-3,156,102,245,92,318,94,388,108,424,98],INK,12)
	b.line([62,tip-4,156,101,245,91,318,93,388,107,424,97],GOLD,6)
	for rib in [Vector2(141,104),Vector2(210,95),Vector2(283,92),Vector2(333,96)]:
		var x:float=rib.x
		var y:float=rib.y
		b.line([x-35,y-23,x-17,y-14,x,y,x-13,y+16,x-27,y+26],Color("#296038"),4)
		if b.k.x>.55:b.line([x-26,y-25,x-13,y-17,x-4,y-10],Color("#d8f46e"),3)
	b.line([161,61,196,53,225,52],FOAM,5)
	b.line([148,165,304,165],INK,16)
	b.line([148,163,304,163],Color("#c88541"),8)
	b.line([178,161,262,161],Color("#ffce64"),3)
	b.line([186,162,183,168],Color("#7f4131"),3)
	for x in [164,288]:
		b.dot(x,165,13,INK)
		b.dot(x,165,9,GOLD)
		b.dot(x,165,4,INK)

static func _jet(b:Brush,w:float) -> void:
	# Wlot w łupinie, dysza we wspólnym punkcie smugi (32,130).
	b.poly([32,86,105,109,153,97,148,163,105,151,32,174],STEEL,6)
	b.poly([36,135,138,132,142,159,106,147,36,169],DEEP)
	b.poly([20,130,23,99,32,86,41,98,44,130,41,162,32,174,23,161],INK,4)
	b.line([32,101,29,130,32,157],GOLD,6)
	b.poly([96,86,118,84,129,174,96,175],GOLD,6)
	b.poly([208,81,170,22+w*9,217,33+w*5,236,63,257,17+w*11,282,30+w*11,261,87],Color("#89cd3d"),5)
	b.poly([294,107,332,61,364,55,401,74,420,119,412,157,376,193,330,197,304,169],SEA,6)
	b.poly([311,139,371,146,414,126,408,156,374,188,333,193],DEEP)
	b.line([358,76,381,82,395,102],ICE,7)
	b.poly([114,90,153,58,213,45,282,56,338,90,344,137,324,180,275,208,198,219,145,196,113,164],Color("#b26735"),7)
	b.poly([118,144,175,172,255,177,299,158,340,122,322,175,273,204,199,215,146,192,117,163],Color("#793d2b"))
	b.poly([120,120,119,93,156,62,211,50,269,60,209,59,157,77],Color("#d6863e"))
	b.poly([122,153,147,180,195,198,249,203,203,214,148,191,121,164],Color("#5a3031"))
	b.line([134,105,161,78,204,65],Color("#ffb64f"),8)
	b.line([40,96,87,111],FOAM,5)
	b.line([106,96,109,119],FOAM,5)
	b.line([197,45,218,58,234,59],Color("#4f962d"),5)
	b.line([272,94,284,109,284,140],Color("#88402a"),4)
	b.line([155,152,188,161,221,159,254,151],Color("#80412d"),5)
	b.poly([297,67,326,80,345,118,344,156,319,192,287,205,302,161,305,118],STEEL,5)
	b.line([316,95,326,121,324,153],FOAM,6)
	b.dot(229,115,41,INK)
	b.dot(229,115,35,GOLD)
	b.dot(229,115,27,DEEP)
	b.poly([205,115,210,101,221,92,237,91,248,99,227,100],SEA)
	b.line([208,119,211,107],ICE,4)
	b.line([244,103,251,113],HOT,5)
	b.line([229,115,239+6*w,99+4*w],FOAM,6)
	b.dot(229,115,6,HOT)
	for x in [143,162,181]:
		b.line([x,120,x-8,141],INK,7)

static func _shell(b:Brush,x:float,y:float,k:float,color:Color) -> void:
	b.poly([x-13*k,y,x-49*k,y-39*k,x-47*k,y-54*k,x-33*k,y-58*k,x-26*k,y-71*k,x-13*k,y-71*k,x,y-80*k,x+14*k,y-71*k,x+29*k,y-70*k,x+35*k,y-58*k,x+48*k,y-51*k,x+49*k,y-36*k,x+14*k,y],color,5)
	if b.k.x>.55:
		b.poly([x-13*k,y-4*k,x-40*k,y-37*k,x-9*k,y-21*k,x+20*k,y-27*k,x+42*k,y-38*k,x+13*k,y-4*k],Color("#46274540"))
		b.line([x-29*k,y-54*k,x-22*k,y-64*k,x-14*k,y-64*k],FOAM,4*k)
	for dx in [-28,0,28]:
		b.line([x+dx*.22*k,y-10*k,x+dx*k,y-(67-absf(dx)*.36)*k],FOAM,5*k)
	b.line([x-14*k,y,x+14*k,y],INK,6)

static func _net(b:Brush,w:float) -> void:
	b.poly([118,123,136,95,180,82,222,87,277,76,321,104,338,162,314,211,256,236,176,233,126,205,104,156],DEEP,6)
	_shell(b,163,144,.98,Color("#fa8f38"))
	_shell(b,248,134+3*w,1.05,Color("#ff7565"))
	_shell(b,296,189,.86,GOLD)
	_shell(b,163,204,.94,Color("#49ced3"))
	_shell(b,226,223,1.26,HOT)
	for style in [[INK,9],[Color("#eeae57"),4]]:
		for rope in [[145,106,202,38,238,38,298,106],[108,148,165,212,208,234],[138,120,204,188,269,232],[198,125,258,188,305,214],[257,120,328,179],[333,144,267,213,235,235],[310,114,232,189,178,232],[252,125,182,184,139,212],[192,123,113,182],[120,109,165,124,230,127,289,122,327,105]]:
			b.line(rope,style[0],style[1])
	b.dot(220,35,23,INK)
	b.dot(220,35,17,STEEL)
	b.dot(220,35,10,INK)
	b.poly([137,88,161,92,160,119,143,125,133,105],GOLD,5)
	b.poly([284,94,305,88,315,102,299,123,281,116],GOLD,5)

## Mocowania mają stałe położenie względem części. Na ruchomych powierzchniach
## końcówka odchyla się w rytm drgań, kontrolka miga tylko przy włączonym ruchu.
static func hardware(c,slot:int,r:Rect2,bits:int,t:float) -> void:
	if bits==0:return
	var b := Brush.new()
	b.c=c
	b.k=r.size/Vector2(440,260)
	b.origin=r.position
	var v = 4.0*sin(t*9) if t>=0 else 0.0
	match slot:
		0:
			if bits&1:
				b.poly([87,175,250,176,262,189,102,192],STEEL,4)
				b.poly([95,178,143,178,132,183,103,184],FOAM)
				b.poly([159,181,173,179,164,188,144,188],ICE)
				b.line([168,189,256,187],DEEP,3)
				for x in [109,234]:
					b.dot(x,183,5,INK)
					b.line([x-2,185,x+2,181],STEEL,2)
			if bits&2:
				b.poly([241,173,330,160,346,180,254,193],GOLD,5)
				b.line([254,181,321,171],FOAM,4)
			if bits&4:
				b.poly([280,170,295,122+v,317,132+v,351,168],ICE,5)
				b.line([299,135+v,309,146+v],FOAM,5)
			if bits&8:
				b.poly([61,159,92,162,100,195,58,197,47,181],DEEP,6)
				b.dot(75,178,11,HOT if v<0 else GOLD)
		1:
			if bits&1:
				b.line([138,149,164,166,287,166,309,147],INK,14)
				b.line([138,149,164,166,287,166,309,147],GOLD,7)
			if bits&2:
				for x in [164,288]:
					b.poly([x-15,126,x+13,128,x+8,173,x-12,173],STEEL,4)
					b.dot(x,157,6,INK)
			if bits&4:
				b.poly([131,145,70,133+v,34,152+v,145,166],SEA,5)
				b.line([73,143+v,111,149],FOAM,4)
			if bits&8:
				b.poly([276,140,365,136,380,148+v,281,165],DEEP,5)
				b.line([332,141,352,153+v],GOLD,9)
		2:
			if bits&1:
				b.line([82,145,128,171,226,173],INK,16)
				b.line([82,145,128,171,226,173],SEA,8)
			if bits&2:
				b.poly([191,161,211,150,304,150,327,165,307,187,209,187],GOLD,6)
				for x in [217,294]:b.line([x,151,x,186],INK,7)
			if bits&4:
				b.poly([73,101,96,98,96,166,74,164],STEEL,5)
				b.dot(85,131,7,ICE if v>0 else DEEP)
			if bits&8:
				b.poly([20,78,56,89,55,172,18,181,28,133],DEEP,6)
				b.line([35,92,44,130+v,33,168],ICE,6)
		3:
			if bits&1:
				b.line([179,112,219,57,262,111],INK,14)
				b.line([179,112,219,57,262,111],STEEL,7)
			if bits&2:
				b.poly([155,132,279,130,270,156,162,155],GOLD,6)
				for x in [182,257]:b.dot(x,144,6,INK)
			if bits&4:b.line([216,48,220+v,91,224,184],DEEP,10)
			if bits&8:
				b.dot(221,140,25,INK)
				b.dot(221,140,18,HOT)
				b.dot(217+v,136,8,GOLD)
	# Końcówki pierwszych dwóch linii i trzy elementy trzeciej.
	if bits<16:return
	var x=[188,220,193,221][slot]
	var y=[166,133,117,129][slot]
	if bits&16:
		b.poly([x-70,y+8,x-37,y+7,x-24,y+24,x-62,y+25],DEEP,4)
		b.line([x-62,y+15,x-41,y+14],ICE,4)
	if bits&32:
		b.poly([x+42,y-10,x+79,y-46+v,x+74,y-8,x+48,y+4],GOLD,4)
		b.line([x+55,y-8,x+70,y-24+v],FOAM,4)
	if bits&64:
		b.line([x-18,y+3,x-16,y-20,x+20,y-20,x+23,y+4],INK,12)
		b.line([x-18,y+3,x-16,y-20,x+20,y-20,x+23,y+4],STEEL,5)
	if bits&128:
		b.poly([x-23,y-38,x+24,y-38,x+28,y-16,x-28,y-16],HOT,4)
		for j in 4:b.line([x-15+j*10,y-33,x-15+j*10,y-21],INK,4)
	if bits&256:
		b.dot(x,y-33,16,INK)
		b.dot(x,y-33,11,SEA)
		b.dot(x+v,y-36,6,ICE)
