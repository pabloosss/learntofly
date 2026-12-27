extends RefCounted

const Loot=preload("res://progression/Loot.gd")
const Costumes=preload("res://render/Costumes.gd")
const INK=Color("#291628")
const GOLD=Color("#ffc047")
const WOOD=["c66829","733d32","19627b","197a9e","299955","7dcced","453899","b73249"]
const TRIM=["ffce59","c3cdd5","47efca","fbaa1e","fff284","eaffff","ef8ae8","7cdd70"]

static func _shape(c,xy,col,width=3):
	var pts=PackedVector2Array()
	for i in range(0,xy.size(),2):pts.append(Vector2(xy[i],xy[i+1]))
	c.draw_colored_polygon(pts,col)
	pts.append(pts[0])
	c.draw_polyline(pts,INK,width,true)

static func _dot(c,p,r,col):
	c.draw_circle(p,r+2,INK,true,-1,true)
	c.draw_circle(p,r,col,true,-1,true)

static func _emblem(c,i,p):
	var light=Color("#fffadb")
	match i:
		0: # Ziarno
			c.draw_line(p+Vector2(-4,10),p+Vector2(4,-9),INK,3,true)
			for j in 3:
				var a=p+Vector2(2-j*2,-6+j*5)
				for s in [-1,1]:c.draw_line(a,a+Vector2(5*s,-4),light,3,true)
		1:
			_dot(c,p-Vector2(0,2),8,light)
			c.draw_rect(Rect2(p+Vector2(-5,3),Vector2(10,6)),light)
			for s in [-1,1]:c.draw_circle(p+Vector2(s*3,-2),2.5,INK)
		2:
			_dot(c,p,8,light)
			c.draw_line(p+Vector2(0,-6),p+Vector2(0,6),INK,5,true)
		3:
			c.draw_line(p+Vector2(-8,7),p+Vector2(0,-8),light,4,true)
			c.draw_line(p+Vector2(8,7),p+Vector2(0,-8),light,4,true)
			c.draw_line(p+Vector2(-9,7),p+Vector2(9,7),light,3,true)
		6:
			c.draw_arc(p,11,-.86,2.1,14,light,2,true)
			_dot(c,p,6,light)
			c.draw_line(p+Vector2(-10,5),p+Vector2(10,-5),INK,3,true)
		_:
			var arms=[8,6,5][[4,5,7].find(i)]
			for j in arms:
				var dir=Vector2.from_angle(j*TAU/arms)
				c.draw_line(p,p+dir*11,light,5 if i!=5 else 3,true)
			if i==4:_dot(c,p,4,GOLD)

static func chest(c:CanvasItem,set_id:int,box:Rect2,openness:float=0.0) -> void:
	var scale_factor=minf(box.size.x/160,box.size.y/136)
	var origin=box.get_center()-Vector2(80,75)*scale_factor
	var wood=Color(WOOD[set_id])
	var rim=Color(TRIM[set_id])
	var shift=clampf(openness,0,1)*32
	c.draw_set_transform(origin,0,Vector2.ONE*scale_factor)
	_shape(c,[10,68,149,68,141,127,129,132,22,132,15,127],wood,5)
	for j in 2:
		var y=86+j*20
		c.draw_line(Vector2(15,y),Vector2(143,y),wood.darkened(.51),3,true)
		c.draw_line(Vector2(23,y+3),Vector2(130,y+3),wood.lightened(.23),2,true)
	_shape(c,[9,67,22,56,136,56,151,67,149,76,11,76],INK)
	if shift>2:_shape(c,[18,68,26,58-shift,134,58-shift,142,68],Color("#fff79f"))
	for x in [18,118]:
		_shape(c,[x,74,x+20,74,x+19,131,x+3,131],rim)
		for y in [84,121]:_dot(c,Vector2(x+10,y),3,Color.WHITE)
	c.draw_set_transform(origin-Vector2(0,shift)*scale_factor,0,Vector2.ONE*scale_factor)
	_shape(c,[6,72,8,47,19,32,31,28,125,28,140,33,151,46,154,71],wood,5)
	c.draw_line(Vector2(17,45),Vector2(142,45),wood.lightened(.38),6,true)
	for x in [20,117]:
		_shape(c,[x-4,69,x-1,46,x+8,28,x+24,28,x+17,46,x+16,69],rim)
		_dot(c,Vector2(x+8,49),3,Color.WHITE)
	_shape(c,[7,61,153,61,154,75,7,75],rim)
	c.draw_set_transform(origin,0,Vector2.ONE*scale_factor)
	_dot(c,Vector2(78,83),23,rim)
	_dot(c,Vector2(78,83),16,wood.darkened(.42))
	_emblem(c,set_id,Vector2(78,83))
	c.draw_set_transform(Vector2.ZERO)

static func _medal(c,item):
	var p=c.size*.5
	var r=minf(p.x,p.y)*.87
	var tone=Loot.COLORS[item.rank]
	var pts=[]
	var n=6+item.rank
	for i in 2*n:
		var point=p+Vector2.from_angle(i*PI/n-PI*.5)*r*(1.09 if i%2==0 else .86)
		pts.append_array([point.x,point.y])
	_shape(c,pts,tone,3)
	_dot(c,p,r*.75,Color("#ffe6aa"))
	_dot(c,p,r*.64,tone.lerp(Color.WHITE,.8))
	if item.set_id>=0:
		var corner=p+Vector2(.69,.49)*r
		_dot(c,corner,r*.31,Color(WOOD[item.set_id]).darkened(.23))
		c.draw_set_transform(corner,0,Vector2.ONE*r*.022)
		_emblem(c,item.set_id,Vector2.ZERO)
		c.draw_set_transform(Vector2.ZERO)

static func icon(u,parent,id:String,box:Rect2)->Control:
	var item=Loot.info(id)
	if item.kind=="skin":return Costumes.preview(u,parent,box,id)
	var c=Control.new()
	c.position=box.position
	c.size=box.size
	c.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	if item.kind=="chest":c.draw.connect(chest.bind(c,item.set_id,Rect2(Vector2.ZERO,c.size)))
	else:
		c.draw.connect(_medal.bind(c,item))
		var side=minf(c.size.x,c.size.y)*.56
		u.pic(c,item.art,Rect2(c.size*.5-Vector2.ONE*side*.5,Vector2.ONE*side))
	return c
