extends RefCounted

## Miniatury modułów na planszy badań. Wspólna skala zachowuje grubość
## obrysu przy zmianie rozdzielczości i proporcji miejsca na ilustrację.
const NAVY = Color("#132237")
const DARK = Color("#34506b")
const STEEL = Color("#789ab4")
const SILVER = Color("#ccdfeb")
const GLOW = Color("#fff9df")
const GOLD = Color("#ffad31")
const RUST = Color("#df5e22")
const TEAL = Color("#16b7ba")
const BLUE = Color("#12778f")
const ICE = Color("#9ffff1")

static func _points(xy: Array) -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.resize(xy.size() / 2)
	for i in pts.size():
		pts[i] = Vector2(xy[2*i], xy[2*i+1])
	return pts

static func _p(c: CanvasItem, xy: Array, fill: Color, edge := 4.0) -> void:
	var shape := _points(xy)
	c.draw_colored_polygon(shape, fill)
	if edge > 0.0:
		shape.append(shape[0])
		c.draw_polyline(shape, NAVY, edge, true)

static func _l(c: CanvasItem, xy: Array, color: Color, width := 3.0) -> void:
	c.draw_polyline(_points(xy), color, width, true)

static func _dot(c: CanvasItem, x: float, y: float, r: float, fill: Color, edge := 3.0) -> void:
	if edge > 0.0:
		c.draw_circle(Vector2(x,y), r+edge*.5, NAVY, true, -1, true)
	c.draw_circle(Vector2(x,y), r-edge*.5, fill, true, -1, true)

static func _bar(c: CanvasItem, xy: Array, color: Color, width: float) -> void:
	var pts := _points(xy)
	c.draw_polyline(pts, NAVY, width+6, true)
	c.draw_polyline(pts, color, width, true)

static func _wheel(c: CanvasItem, pos: Vector2, r: float, color: Color) -> void:
	var shape := PackedVector2Array()
	for i in 8:
		for j in 4:
			var a := TAU*(4*i+j+.5)/32.0
			shape.append(pos+Vector2.from_angle(a)*r*(.78 if j==0 or j==3 else 1.0))
	c.draw_colored_polygon(shape,color)
	shape.append(shape[0])
	c.draw_polyline(shape,NAVY,3,true)
	_dot(c,pos.x,pos.y,r*.53,STEEL)
	_dot(c,pos.x,pos.y,r*.25,DARK)
	c.draw_arc(pos,r*.6,3.55,5.08,9,GLOW,2.4,true)

static func draw(c: CanvasItem, name: String, box: Rect2) -> void:
	var s := minf(box.size.x/100.0, box.size.y/78.0)
	if s <= 0.0:return
	c.draw_set_transform(box.get_center()-Vector2(50,39)*s,0.0,Vector2.ONE*s)
	match name:
		"Ślizgi":
			for i in 2:
				var x := 8+14*i
				var y := 34+24*i
				_p(c,[x,y,x+49,y-10,x+65,y-22,x+60,y-5,x+50,y+1,x+6,y+11],SILVER)
				_l(c,[x+7,y+6,x+47,y-2],TEAL,4)
				_p(c,[x+17,y-4,x+21,y-14,x+32,y-17,x+39,y-8],GOLD,3)
		"Łożyska":
			_dot(c,64,28,21,STEEL,4)
			_dot(c,64,28,12,BLUE)
			_dot(c,64,28,7,NAVY)
			_dot(c,40,43,29,SILVER,4)
			_dot(c,40,43,23,DARK,2)
			for i in 8:
				var ball := Vector2(40,43)+Vector2.from_angle(TAU*i/8.0)*17.0
				_dot(c,ball.x,ball.y,5,GOLD,1.8)
			_dot(c,40,43,11,STEEL)
			_dot(c,40,43,6,NAVY,0)
		"Lekka rama":
			_bar(c,[15,53,37,18,59,46,15,53],TEAL,7)
			_bar(c,[37,18,73,14,59,46,86,52,73,14],SILVER,6)
			_bar(c,[28,15,45,13],GOLD,6)
			for p in [Vector2(15,53),Vector2(59,46),Vector2(86,52)]:
				_dot(c,p.x,p.y,8,GOLD)
				_dot(c,p.x,p.y,2.5,DARK,0)
		"Owiewka":
			_p(c,[10,59,19,30,30,17,45,13,61,17,78,33,90,54,60,64],TEAL)
			_p(c,[12,57,20,30,31,18,39,16,30,27,25,48,54,59],BLUE,0)
			_l(c,[44,15,57,24,73,54],NAVY,5)
			_l(c,[30,33,37,24,44,22],ICE,5)
			_l(c,[51,19,60,23,71,35],GLOW,3)
			_p(c,[9,54,53,57,91,49,94,58,56,68,6,63],GOLD)
			_dot(c,18,59,2,NAVY,0)
			_dot(c,81,56,2,NAVY,0)
		"Wyrzutnik":
			_bar(c,[19,22,82,57],STEEL,10)
			_p(c,[17,10,38,19,26,38,8,27],TEAL)
			_l(c,[12,17,31,26],GLOW)
			_p(c,[73,40,92,51,80,70,62,60],GOLD)
			for i in 4:
				var x := 32+i*10
				var y := 32+i*5
				_bar(c,[x-4,y+11,x+7,y-10],GOLD,4)
		"Dźwigar":
			_p(c,[9,44,81,10,90,16,88,36,19,69,11,64],STEEL)
			_l(c,[13,50,85,16],GLOW)
			_l(c,[17,61,85,30],DARK,5)
			for i in 4:_dot(c,27+i*15,49-i*7,4,NAVY,0)
			_p(c,[6,42,18,36,27,65,16,70],GOLD)
			_p(c,[74,13,84,8,94,35,84,40],TEAL)
		"Poszycie":
			_p(c,[18,33,67,13,94,38,46,66,19,58],STEEL)
			_p(c,[7,25,63,7,85,34,32,59],SILVER)
			_p(c,[29,19,42,15,65,43,52,49],TEAL,2)
			_l(c,[15,27,28,23],GLOW,4)
			for p in [Vector2(19,31),Vector2(34,48),Vector2(61,16),Vector2(75,32)]:
				_dot(c,p.x,p.y,2.5,DARK,0)
		"Lotki":
			_p(c,[6,45,67,11,93,19,25,53],SILVER)
			_p(c,[25,53,93,19,90,34,39,64],TEAL)
			_p(c,[58,36,93,19,90,34,68,47],GOLD,3)
			_l(c,[31,54,57,41],ICE)
			_dot(c,45,43,4,DARK,2)
			_dot(c,79,26,4,DARK,2)
		"Profil polarny":
			_p(c,[8,45,10,32,22,23,39,21,61,25,94,43,55,53,22,56,11,51],TEAL)
			_p(c,[10,44,29,46,55,43,87,42,53,51,24,54,15,51],BLUE,0)
			_l(c,[16,36,24,29,38,27],GLOW,4)
			_l(c,[26,43,76,43],NAVY)
			for i in 3:
				var v := Vector2.from_angle(i*PI/3.0)*12
				c.draw_line(Vector2(68,54)-v,Vector2(68,54)+v,ICE,4,true)
		"Przewód":
			var path := [14,22,32,15,46,17,51,27,45,51,53,60,69,60,84,50]
			_bar(c,path,TEAL,12)
			_l(c,[25,20,35,17,44,20,47,26],ICE,3)
			_p(c,[7,14,21,9,29,30,15,35],GOLD)
			_p(c,[69,47,81,37,94,54,82,65],GOLD)
			_l(c,[14,13,21,30],RUST)
			_l(c,[77,42,88,56],RUST)
		"Zbiornik":
			_p(c,[14,34,24,19,66,11,80,15,89,29,85,46,75,54,32,64,18,57],TEAL)
			_p(c,[18,49,35,51,83,39,78,50,32,61,22,57],BLUE,0)
			_l(c,[28,25,65,18,74,19],ICE,5)
			for x in [30,58]:
				var y: float = 18-(x-30)*.2
				_p(c,[x,y,x+10,y-2,x+18,y+42,x+8,y+44],SILVER,3)
			_p(c,[7,35,16,33,20,49,10,51],GOLD)
			_dot(c,52,36,9,GOLD,2.5)
			_l(c,[51,36,55,31],DARK,2)
		"Wtryskiwacz":
			_p(c,[65,9,91,26,78,43,53,26],STEEL)
			_p(c,[43,19,78,46,60,61,30,37],SILVER)
			_p(c,[34,31,64,55,56,63,27,40],GOLD)
			_p(c,[27,41,43,53,28,63,18,54],BLUE)
			_l(c,[62,16,81,29],GLOW)
			_l(c,[44,27,61,40],TEAL,5)
			for i in 3:_l(c,[15+i*4,57+i*3,5+i*8,62+i*5],ICE,3)
		"Dysza":
			_p(c,[11,12,53,25,77,25,89,37,82,53,51,52,11,66,23,40],STEEL)
			_p(c,[17,53,52,42,84,38,79,49,50,49,16,61],DARK,0)
			_p(c,[7,38,9,19,14,12,21,21,25,39,20,59,13,65,8,55],NAVY,2)
			_l(c,[15,22,18,38,15,55],ICE,5)
			_l(c,[28,25,51,31],GLOW,5)
			_p(c,[50,21,62,22,61,56,48,56],GOLD)
			_l(c,[70,27,70,51],TEAL,5)
		"Zaczep":
			_dot(c,53,15,11,SILVER,4)
			_dot(c,53,15,5,NAVY,0)
			_p(c,[43,24,62,24,62,37,70,44,70,56,62,67,48,72,35,68,25,55,24,38,34,46,40,56,51,57,56,48,45,39],GOLD)
			_l(c,[32,53,41,63,54,63,61,57],RUST,4)
			_p(c,[38,24,66,24,67,35,38,35],STEEL)
			_l(c,[43,28,60,28],GLOW)
		"Wzmocnienie":
			_p(c,[15,15,83,15,83,44,74,56,50,71,26,58,15,46],STEEL)
			_p(c,[24,24,74,24,74,43,67,51,50,61,31,50,24,42],DARK,3)
			_p(c,[30,40,50,26,70,40,70,49,50,36,30,49],GOLD,2)
			for x in [21,77]:_dot(c,x,21,3,GLOW,1)
			_dot(c,50,50,4,ICE,2)
		"Linka":
			_bar(c,[46,42,68,55,84,47],SILVER,4)
			_dot(c,85,43,9,GOLD)
			_dot(c,85,43,4,NAVY,0)
			_dot(c,49,33,25,STEEL,4)
			for i in 5:_dot(c,48-i*4,34+i*2,19,DARK if i%2==0 else TEAL,2)
			_dot(c,31,44,24,SILVER,4)
			_dot(c,31,44,17,TEAL)
			_dot(c,31,44,9,DARK)
			_dot(c,30,42,4,ICE,0)
		"Amortyzator":
			_bar(c,[19,60,81,16],SILVER,8)
			_bar(c,[27,54,61,30],TEAL,17)
			_dot(c,18,61,10,GOLD)
			_dot(c,81,16,10,GOLD)
			_dot(c,18,61,4,DARK,0)
			_dot(c,81,16,4,DARK,0)
			for i in 4:
				var x := 31+i*10
				var y := 50-i*7
				_bar(c,[x-5,y-12,x+6,y+12],GOLD,4)
		"Łopaty":
			_p(c,[8,25,72,10,91,20,87,29,13,36],SILVER)
			_p(c,[9,25,28,21,30,34,13,36],GOLD,3)
			_p(c,[17,45,85,40,91,51,28,65,10,58],TEAL)
			_p(c,[69,41,85,40,91,51,74,55],GOLD,3)
			_l(c,[33,51,62,47],ICE)
			_dot(c,81,22,4,DARK,2)
			_dot(c,20,54,4,DARK,2)
		"Przekładnia":
			_wheel(c,Vector2(66,27),22,TEAL)
			_wheel(c,Vector2(35,45),28,GOLD)
		"Stabilizator":
			_p(c,[10,48,48,37,87,40,93,48,51,59,23,59],SILVER)
			_p(c,[36,46,51,12,69,8,64,46],TEAL)
			_l(c,[49,26,66,21],GOLD,7)
			_p(c,[23,52,48,44,65,46,48,54,32,62],GOLD,3)
			_l(c,[74,48,87,44],BLUE)
		"Wirnik":
			for i in 3:
				var angle := i*TAU/3.0
				var shape := PackedVector2Array()
				for v in [Vector2(-6,0),Vector2(-14,-26),Vector2(-5,-33),Vector2(9,-32),Vector2(5,-5)]:
					shape.append(Vector2(50,41)+v.rotated(angle))
				c.draw_colored_polygon(shape,SILVER)
				shape.append(shape[0])
				c.draw_polyline(shape,NAVY,4,true)
				c.draw_line(Vector2(50,41)+Vector2(-10,-23).rotated(angle),Vector2(50,41)+Vector2(6,-23).rotated(angle),TEAL,6,true)
			_dot(c,50,41,13,GOLD,4)
			_dot(c,50,41,5,DARK,2)
		"Osłona":
			_p(c,[9,51,17,30,38,14,61,13,80,27,93,55,30,64],STEEL)
			_p(c,[22,40,42,21,58,21,72,32,81,48,34,54],TEAL)
			_l(c,[37,40,63,36],DARK,5)
			_l(c,[43,47,68,43],DARK,4)
			_l(c,[19,34,37,19,49,18],GLOW)
			_dot(c,22,52,5,GOLD)
			_dot(c,83,51,4,GOLD)
		"Lekki stelaż":
			_bar(c,[12,55,42,14,88,55,12,55,40,35,57,55],STEEL,6)
			_bar(c,[42,14,57,55,74,30],TEAL,6)
			for v in [Vector2(12,55),Vector2(42,14),Vector2(88,55),Vector2(57,55)]:
				_dot(c,v.x,v.y,7,GOLD)
		"Prowadnica":
			for i in 2:
				var x := 8+i*12
				var y := 39+i*21
				_p(c,[x,y,x+63,y-29,x+72,y-24,x+71,y-15,x+8,y+12,x,y+8],STEEL)
				_l(c,[x+6,y+1,x+63,y-24],GLOW,3)
				_p(c,[x+24,y-10,x+37,y-17,x+49,y-1,x+34,y+5],TEAL if i==0 else GOLD,3)
		"Napinacz":
			_bar(c,[12,56,35,16,85,42],STEEL,10)
			_bar(c,[13,57,79,56],TEAL,8)
			_wheel(c,Vector2(36,21),16,GOLD)
			_wheel(c,Vector2(79,50),15,SILVER)
			_dot(c,15,56,8,RUST)
		"Dyfuzor":
			_p(c,[8,36,29,18,89,12,70,42,93,65,28,58],BLUE)
			_p(c,[8,36,28,35,70,42,93,65,28,58],TEAL)
			_l(c,[23,26,66,21],ICE,4)
			for i in 3:
				var x=29+i*16
				_bar(c,[x,38+i*2,x+7,56+i*2],GOLD,4)
		"Zderzak":
			_bar(c,[25,42,14,54,30,65,49,46],STEEL,9)
			_p(c,[12,35,74,14,92,28,90,45,33,63,12,53],GOLD)
			_p(c,[12,35,34,43,91,27,90,45,33,63,12,53],RUST)
			for i in 3:
				var x=40+i*17
				_l(c,[x,44-i*5,x+6,53-i*5],NAVY,5)
			_l(c,[30,33,69,21],GLOW,4)
		"Ogniwo":
			for x in [16,54]:
				_p(c,[x+7,12,x+20,12,x+20,20,x+7,20],GOLD,3)
				_p(c,[x,23,x+6,18,x+23,18,x+29,23,x+29,61,x+23,66,x+6,66,x,61],TEAL)
				_p(c,[x+1,27,x+28,27,x+28,35,x+1,35],GOLD,2)
				_l(c,[x+6,40,x+6,55],ICE,4)
			_p(c,[54,26,34,47,45,47,40,64,62,40,49,40],GOLD,3)
		"Chłodnica":
			_bar(c,[9,38,20,38,20,18,76,18,76,55,91,55],GOLD,9)
			_p(c,[14,18,79,18,86,24,86,61,14,61],DARK)
			for i in 6:
				var x=21+11*i
				_l(c,[x,24,x,55],ICE if i%2==0 else TEAL,5)
			_bar(c,[10,18,88,18],SILVER,6)
			_bar(c,[10,61,88,61],STEEL,6)
		"Grot":
			_bar(c,[13,60,67,31],GOLD,9)
			_p(c,[16,50,5,44,26,35,35,43,34,56,17,68],TEAL)
			_p(c,[35,29,91,8,66,60,60,40,54,35],SILVER)
			_p(c,[54,35,91,8,66,60,60,40],STEEL,3)
			_l(c,[47,28,72,18],GLOW,4)
	c.draw_set_transform(Vector2.ZERO)
