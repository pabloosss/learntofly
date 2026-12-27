extends Control

## Rysunki dwunastu bonusów. Numer na kalendarzu i ustawienie rampy zależą
## od zakupów w bieżącym zapisie.
const C=Color("#29182a")
const PAPER=Color("#fffcde")
const CORAL=Color("#ed7058")
const GOLD=Color("#ffbe55")
const SKY=Color("#8cd1da")
const OCEAN=Color("#42788d")
var item=0
var day_number=0
var ramp=0.0

func ring(x,y,r,col,w=2.2):
	draw_circle(Vector2(x,y),r,col,true,-1,true)
	draw_circle(Vector2(x,y),r,C,false,w,true)

func pen(points,color=C,w=2.0):
	var path=PackedVector2Array()
	for i in range(0,points.size(),2):
		path.append(Vector2(points[i],points[i+1]))
	draw_polyline(path,color,w,true)

func card(points,col):
	var path=PackedVector2Array()
	for i in range(0,points.size(),2):
		path.append(Vector2(points[i],points[i+1]))
	draw_colored_polygon(path,col)
	path.append(path[0])
	draw_polyline(path,C,2.1,true)

func _draw():
	draw_set_transform(size*0.5,0.0,Vector2.ONE*size.y/66.0)
	match item:
		0:
			card([-27,-20,26,-20,30,26,-25,28],SKY)
			card([-29,-24,24,-24,26,23,-28,25],PAPER)
			card([-29,-24,24,-24,25,-13,-28,-12],CORAL)
			for x in [-18,0,17]:
				ring(x,-18,2.6,PAPER,1.3)
				pen([x,-18,x-1,-28,x+2,-30],C,3)
			var n=day_number
			if n<0:pen([-19,5,-10,5],C,3)
			if n==0:
				draw_arc(Vector2(0,5),10,0,TAU,33,C,3,true)
			elif n==-1:pen([0,2,7,-5,7,16,0,16,14,16],C,3.5)
			else:pen([-1,1,1,-4,7,-6,13,-4,14,1,10,7,0,16,16,16],C,3.5)
		1,9:
			card([-30,-22,19,-28,30,17,28,21,-21,29,-25,27],OCEAN)
			card([-23,13,22,10,26,18,-20,25,-24,24],PAPER)
			card([-29,-23,18,-29,26,12,-21,20],GOLD if item==9 else SKY)
			pen([-22,-24,-14,18])
			if item==1:
				pen([11,-16,3,-18,-3,-15,-4,-11,0,-8,10,-7,14,-4,13,0,8,3,-1,3],C,3)
				pen([2,-22,8,8],C,2.4)
			else:
				draw_arc(Vector2(5,-9),10,2.2,7.23,31,C,3.4,true)
				pen([-6,4,0,3,-1,-1,0,3,-6,4],C,3.4)
				pen([11,-2,11,2,17,1],C,3.4)
			pen([-12,21,-10,29,-6,26,-1,28,-2,20],CORAL,3.5)
		2:
			card([-28,20,-21,3,-13,-5,-16,4,-8,-11,4,-18,0,-9,10,-21,27,-26,35,-26,32,-13,27,-5,19,-7,24,-2,13,7,1,9,5,12,-7,16,-14,15,-15,18],CORAL)
			pen([-26,18,-15,8,5,-8,26,-21],GOLD,5.4)
			pen([-37,28,-12,7,14,-13],C,2.8)
			pen([-35,27,-18,11],PAPER,1.2)
			pen([16,-18,26,-22],PAPER,1.8)
		4:
			ring(-5,1,28,PAPER)
			ring(-5,1,22,CORAL,1.3)
			ring(-5,1,15,PAPER,1.3)
			ring(-5,1,8,CORAL,1.3)
			pen([-5,1,34,-23],C,3.6)
			card([17,-13,19,-21,32,-28,30,-21,38,-20,25,-12],SKY)
		5:
			card([-31,11,14,-21,31,-1,-17,24],SKY)
			card([-34,8,-20,-2,-8,17,-22,25],CORAL)
			card([-41,15,-34,10,-25,22,-32,27],GOLD)
			pen([12,-21,20,-26,36,-4,30,0])
			pen([-11,2,9,-12],PAPER,4)
			for i in range(3):pen([17+i*3,-24+i*4,25+i*3,-28+i*4],C,1.4)
		6:
			ring(0,1,22,OCEAN)
			draw_circle(Vector2(-4,-3),16,SKY,true,-1,true)
			draw_arc(Vector2(-1,1),16,3.5,4.6,18,PAPER,3,true)
			pen([-21,-3,-33,-3,-41,1,-40,6,-34,10,-21,12,4,10,29,6,40,0,41,-5,35,-8,21,-9],C,3.1)
			pen([-38,6,-28,9,-10,10,19,7,36,1],GOLD,3.5)
			ring(29,-21,6,GOLD,1.5)
			ring(-28,22,4,CORAL,1.5)
		8:
			var tip=Vector2(35,-7-clampf(ramp*0.53,-5.3,15.9))
			card([-35,14,35,tip.y,35,18,-35,19],GOLD)
			card([-38,10,36,tip.y-5,39,tip.y+1,-36,16],SKY)
			pen([8,6,25,15,28,0])
			pen([-38,22,43,21],C,2.6)
			pen([-35,3,-14,-13,8,-21,17,-21,11,-26,18,-21,12,-15],CORAL,3)
		10:
			card([-38,-19,36,-20,38,20,-36,23],C)
			card([-34,-15,32,-16,33,6,-32,8],PAPER)
			for x in [-21,20]:
				ring(x,-5,9,OCEAN)
				ring(x,-5,4,PAPER,1.5)
			card([-10,-12,9,-12,9,3,-10,3],CORAL)
			pen([-23,14,22,13],SKY,4.5)
			pen([27,13,31,13],GOLD,4.5)
		11:
			ring(0,0,29,OCEAN)
			ring(0,0,24,PAPER,1.6)
			for i in range(11):
				var ray=Vector2.from_angle(2.35+0.47*i)
				draw_line(ray*17,ray*22,C if i<8 else CORAL,2.3,true)
			pen([-6,7,12,-15],CORAL,3.7)
			ring(0,0,3.6,GOLD,1.5)
			pen([-6,14,6,14],C,3.5)

static func icon(u, root, index: int, box: Rect2) -> Control:
	if index in [3,7]:return u.pic(root,"jet" if index==3 else "tank",box)
	var art = new()
	art.item = index
	art.day_number = -mini(2,u.s.perks[0])
	art.ramp = u.s.ramp_angle
	art.position = box.position
	art.size = box.size
	art.pivot_offset = box.size*.5
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(art)
	return art
