extends RefCounted

const Loot=preload("res://progression/Loot.gd")
const Costumes=preload("res://render/Costumes.gd")
const INK=Color("#291628")
const GOLD=Color("#ffc047")
const WOOD=["c66829","733d32","19627b","197a9e","299955","7dcced","453899","b73249","c97132","416bb1","f48d17","b42854"]
const TRIM=["ffce59","c3cdd5","47efca","fbaa1e","fff284","eaffff","ef8ae8","7cdd70","9295a2","c2eaff","ffe05f","4ee0a4"]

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
		8,9:
			c.draw_circle(p-Vector2(0,4),5,INK,true,-1,true)
			c.draw_line(p,p+Vector2(0,9),INK,6,true)
		10,11:
			var star=[]
			for j in 10:
				var v=p+Vector2.from_angle(PI*.2*j-PI*.5)*(13 if j%2==0 else 6)
				star.append_array([v.x,v.y])
			_shape(c,star,light,2)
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
	if set_id>=8:
		_supply(c,set_id,box,clampf(openness,0.,1.))
		return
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

static func _supply(c:CanvasItem,i:int,box:Rect2,opened:float):
	var wood=Color(WOOD[i])
	var rim=Color(TRIM[i])
	var w=201. if i==10 else 147.
	var h=150. if i==11 else (117. if i==8 else 131.)
	var scale1=minf(box.size.x/w,box.size.y/(h+32.*opened))
	var center=box.get_center()+Vector2(0,h*.5-61+16*opened)*scale1
	var zoom=Vector2.ONE*scale1
	var gloss=Color("#fff8cf")
	if i==10:
		for side in [-1,1]:
			c.draw_set_transform(center,0,Vector2(side,1)*zoom)
			_shape(c,[51,4,96,-33,94,-13,82,-2,91,-6,86,8,74,16,81,16,73,28,57,36],rim,5)
			c.draw_line(Vector2(66,0),Vector2(88,-20),gloss,4,true)
	c.draw_set_transform(center,0,zoom)
	_shape(c,[-64,-7,65,-7,61,44,55,53,-53,53,-61,47],wood,5)
	for y in [12,30,46]:
		c.draw_line(Vector2(-60,y),Vector2(60,y),wood.darkened(.5),3,true)
		c.draw_line(Vector2(-56,y+3),Vector2(55,y+3),wood.lightened(.26),2,true)
		if i==8:
			c.draw_polyline(PackedVector2Array([Vector2(-30,y-4),Vector2(-16,y-9),Vector2(29,y-8)]),Color("#8e4428"),2,true)
	for x in [-59,39]:
		_shape(c,[x,-2,x+19,-2,x+17,51,x+2,51],rim)
		c.draw_rect(Rect2(x+3,4,13,10),rim.darkened(.29))
		for y in [21,42]:_dot(c,Vector2(x+10,y),3,gloss)
	if i!=8:
		_shape(c,[-63,38,64,38,60,54,-58,54],rim)
		c.draw_line(Vector2(-57,42),Vector2(52,42),gloss,3,true)
	var lift=32.*opened
	if opened>0:
		_shape(c,[-61,0,-53,-10-lift,53,-10-lift,61,0],gloss)
	var top=center-Vector2(0,lift)*scale1
	c.draw_set_transform(top,0,zoom)
	if i==8:_shape(c,[-65,-1,-64,-32,-53,-44,50,-43,65,-33,65,0],wood,5)
	else:_shape(c,[-65,-1,-64,-32,-53,-49,-32,-59,33,-59,53,-49,65,-30,65,0],wood,5)
	c.draw_line(Vector2(-57,-29),Vector2(58,-29),wood.lightened(.39),7,true)
	for side in [-1,1]:
		c.draw_set_transform(top,0,Vector2(side,1)*zoom)
		var y=-43 if i==8 else -54
		_shape(c,[39,-3,40,-30,32,y,49,y+4,58,-32,59,-3],rim)
		c.draw_line(Vector2(42,y+6),Vector2(49,-30),gloss,4,true)
		_dot(c,Vector2(49,-21),3,Color.WHITE)
		if i==11:
			_shape(c,[0,-52,17,-79,38,-80,44,-62,31,-47,8,-44],rim,4)
			_shape(c,[9,-53,29,-67,32,-57],Color("#0c8671"),2)
	c.draw_set_transform(top,0,zoom)
	if i==11:_dot(c,Vector2(0,-54),11,GOLD)
	_shape(c,[-67,-13,67,-13,67,2,-67,2],rim,4)
	c.draw_line(Vector2(-61,-9),Vector2(62,-9),gloss,3,true)
	_shape(c,[-23,-18,0,-27,23,-18,21,11,0,27,-21,11],rim,4)
	_dot(c,Vector2.ZERO,15,wood if i!=10 else Color("#bc2937"))
	_emblem(c,i,Vector2.ZERO)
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
