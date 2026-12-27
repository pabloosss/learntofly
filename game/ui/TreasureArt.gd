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
	if width<=0:return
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
	var shift=clampf(openness,0,1)*32
	var scale_factor=minf(box.size.x/160,box.size.y/(112.+shift))
	var origin=box.get_center()-Vector2(80,80-shift*.5)*scale_factor
	var wood=Color(WOOD[set_id])
	var rim=Color(TRIM[set_id])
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

# Punkt (0,0) jest na krawędzi wieka, przednia ścianka biegnie od
# (-73,-5) do (46,4). Tylna krawędź jest wyżej o 13 jednostek.
const LIGHT=Color("#fff6c4")
const BRASS=Color("#ffbc31")
const SAIL=Color("#eafaff")
const STEEL=Color("#94adc7")
const COBALT=Color("#315491")
const BERRY=Color("#ca234b")
const FIR=Color("#0c956e")

static func _shine(c,p:Vector2,r:float):
	var x=p.x
	var y=p.y
	_shape(c,[x,y-r,x+r*.23,y-r*.22,x+r*.75,y,x+r*.23,y+r*.22,x,y+r,x-r*.23,y+r*.22,x-r*.75,y,x-r*.23,y-r*.22],Color.WHITE,0)

static func _supply(c:CanvasItem,i:int,box:Rect2,opened:float):
	var x_radius=112. if i==10 else 86.
	var height=[51.,70.,78.,85.][i-8]
	# Przy otwarciu widzimy coraz więcej wnętrza. Klamra pozostaje
	# na pokrywie i razem z nią cofa się w kierunku zawiasów.
	var lift=44.*opened
	var retreat=5.*opened
	var foreshorten=1.-.18*opened
	var top=height*foreshorten+lift
	var unit=minf(box.size.x/(2.*x_radius),box.size.y/(top+64.))
	var center=box.get_center()+Vector2(0.,(top-64.)*.5)*unit
	var zoom=Vector2.ONE*unit
	c.draw_set_transform(center,0.,zoom)
	if i==10:_wings(c,center,zoom,opened)
	_hull(c,i)
	if opened>.001:
		_shape(c,[-72,-5,-47,-19,73,-11,46,5],INK,3)
		_shape(c,[-63,-6,-46,-15,63,-10,42,1],Color("#ffb833"),0)
		var gold=Color("#ffe05c") if i!=9 else Color("#81faff")
		var glint=Color("#fffccf") if i!=9 else SAIL
		_shape(c,[-62,-5,-68,-11-lift,-48,-13-lift,62,-12-lift,56,-7,42,0],gold,0)
		_shape(c,[-52,-6,-60,-10-lift,52,-8-lift,42,0],glint,0)
		_shape(c,[-32,-5,-47,-6-lift,-10,-6-lift,-6,-3],Color.WHITE,0)
		_shape(c,[2,-2,7,-4-lift,24,-4-lift,15,-2],Color.WHITE,0)
	c.draw_set_transform(center+Vector2(retreat,-lift)*unit,0.,Vector2(1.,foreshorten)*unit)
	match i:
		8:_timber(c)
		9:_propeller(c)
		10:_crown(c)
		11:_parcel(c)
	if opened>.05:
		c.draw_set_transform(center,0.,zoom)
		for j in 4:
			var start=Vector2([-64.,-36.,21.,54.][j],-6.+j*1.1)
			_shine(c,start+Vector2(-14.+9.*j,-16.-5.*j)*opened,opened*(5.+j%2*4.))
	c.draw_set_transform(Vector2.ZERO)

static func _hull(c,i:int):
	var base=[Color("#ce6e31"),COBALT,Color("#de7215"),BERRY][i-8]
	var rim=[Color("#82808a"),STEEL,BRASS,FIR][i-8]
	var gloss=[Color("#dbcbc2"),SAIL,LIGHT,Color("#7fe2af")][i-8]
	# Boczna ścianka jest chłodniejsza i leży w cieniu wieka.
	_shape(c,[42,4,75,-11,70,37,44,58,39,49],base.darkened(.37),5)
	_shape(c,[-73,-6,46,3,44,58,-68,48],base,5)
	_shape(c,[-70,-3,44,5,43,17,-69,8],base.darkened(.28),0)
	c.draw_line(Vector2(50,9),Vector2(69,-2),rim,3,true)
	if i==8:
		for j in 2:
			var h=13+j*17
			c.draw_line(Vector2(-68,h),Vector2(42,h+9),Color("#713135"),3,true)
			c.draw_line(Vector2(-59,h+3),Vector2(33,h+10),Color("#ffa34d"),2,true)
			c.draw_line(Vector2(47,h+8),Vector2(71,h-6),INK,2,true)
		_shape(c,[-58,40,22,6,36,13,-44,48],Color("#ed9035"),3)
		c.draw_line(Vector2(-48,39),Vector2(17,12),Color("#ffbf55"),3,true)
		_shape(c,[-39,20,-28,18,-16,21,-29,21],Color("#83362c"),0)
		_shape(c,[1,39,15,37,29,41,12,40],Color("#85332e"),0)
	elif i==9:
		_shape(c,[-53,8,25,14,24,44,-49,39],Color("#182f59"),3)
		for k in 3:
			var x=-43+10*k
			c.draw_line(Vector2(x,21),Vector2(x+5,32),Color("#75e7ff"),4,true)
			c.draw_line(Vector2(11-x-40,25),Vector2(6-x-40,36),Color("#75e7ff"),4,true)
	elif i==10:
		_shape(c,[-52,8,26,13,26,46,-50,40],Color("#a93627"),3)
		for x in [-42,15]:
			var y=24 if x<0 else 28
			_shape(c,[x-9,y,x,y-10,x+9,y,x,y+11],BRASS,2)
			c.draw_line(Vector2(x-3,y),Vector2(x,y-5),LIGHT,2.4,true)
	else:
		_shape(c,[-31,0,3,4,2,53,-30,51],FIR,3)
		_shape(c,[-23,3,-15,2,-16,50,-23,50],Color("#61d099"),0)
		for p in [Vector2(-46,23),Vector2(17,30),Vector2(59,19)]:_shine(c,p,8)
	_shape(c,[-69,36,44,46,71,29,71,40,45,59,-68,49],rim,4)
	_shape(c,[45,49,69,34,69,39,46,55],rim.darkened(.36),0)
	c.draw_line(Vector2(-63,40),Vector2(40,49),gloss,2.8,true)
	for j in 2:
		var x=-71+j*97
		var y=-4+j*7
		_shape(c,[x,y,x+18,y+1,x+17,y+44,x+13,y+52,x+3,y+51],rim,3)
		c.draw_line(Vector2(x+4,y+11),Vector2(x+6,y+44),gloss,2.7,true)
		for h in [14,39]:_dot(c,Vector2(x+10,y+h),2.1,gloss)

static func _timber(c):
	# Skrzynka farmerska z klepkami, blachą na rogach i mosiężnym zamkiem.
	_shape(c,[-76,-5,-76,-33,-52,-48,66,-41,75,-35,75,-10,46,5],Color("#e88c40"),5)
	_shape(c,[-73,-32,-51,-45,68,-39,45,-25],Color("#ffc462"),0)
	_shape(c,[45,-24,72,-37,72,-11,45,2],Color("#894633"),3)
	c.draw_line(Vector2(-75,-32),Vector2(45,-25),INK,3,true)
	c.draw_line(Vector2(-74,-18),Vector2(45,-10),Color("#853e2e"),3,true)
	c.draw_line(Vector2(-62,-28),Vector2(30,-22),LIGHT,3,true)
	for x in [-70,26]:
		var y=-32 if x<0 else -26
		_shape(c,[x,y,x+22,y-14,x+39,y-13,x+17,y+1,x+17,y+28,x,y+27],Color("#9a9490"),3)
		_shape(c,[x+3,y,x+23,y-12,x+32,y-11,x+15,y+1],Color("#ddd6bd"),0)
		_dot(c,Vector2(x+8,y+12),2.6,LIGHT)
	_shape(c,[-32,-16,-23,-21,-1,-19,5,-12,4,10,-3,18,-26,16,-32,10],BRASS,4)
	c.draw_line(Vector2(-28,-13),Vector2(-5,-15),LIGHT,3,true)
	_emblem(c,8,Vector2(-14,0))

static func _propeller(c):
	# Pokrywa z giętej blachy. W górnej krawędzi siedzi gumowy uchwyt.
	_shape(c,[-33,-39,-31,-59,-23,-66,15,-64,21,-58,22,-42,10,-40,10,-54,-20,-55,-21,-40],COBALT,4)
	c.draw_line(Vector2(-22,-62),Vector2(11,-61),SAIL,2,true)
	_shape(c,[-76,-5,-76,-34,-63,-48,-40,-55,54,-49,73,-37,75,-10,46,5],STEEL,5)
	_shape(c,[-73,-34,-62,-46,-39,-52,54,-47,34,-38,43,-26],SAIL,0)
	_shape(c,[-64,-32,-17,-29,-42,-8,-65,-9],Color("#c8e8f3"),0)
	_shape(c,[-9,-28,10,-27,-12,-6,-31,-7],SAIL,0)
	_shape(c,[45,-26,34,-39,53,-49,73,-36,74,-10,45,4],Color("#5a83b1"),3)
	c.draw_line(Vector2(-76,-34),Vector2(44,-26),INK,3,true)
	for x in [-66,19]:
		var y=-35 if x<0 else -28
		_shape(c,[x,y,x+11,y-13,x+28,y-12,x+17,y+1,x+17,y+29,x,y+28],COBALT,3)
		c.draw_line(Vector2(x+3,y),Vector2(x+11,y-10),Color("#5aeafa"),3,true)
		_dot(c,Vector2(x+8,y+14),3,SAIL)
	_shape(c,[-78,-12,45,-4,76,-19,75,-8,46,7,-78,-2],STEEL,3)
	c.draw_line(Vector2(-74,-9),Vector2(42,-1),SAIL,3,true)
	var p=Vector2(-14,-3)
	_dot(c,p,22,SAIL)
	_dot(c,p,16,Color("#146db0"))
	for j in 3:
		var d=Vector2.from_angle(j*TAU/3.-.7)
		c.draw_line(p+d*4,p+d*12,SAIL,5,true)
		c.draw_circle(p+d*11,3.8,SAIL,true,-1,true)
	_dot(c,p,4,BRASS)
	_shine(c,Vector2(57,-37),9)

static func _wings(c,center:Vector2,zoom:Vector2,opened:float):
	for side in [-1,1]:
		c.draw_set_transform(center,-side*opened*.09,Vector2(side,1)*zoom)
		_shape(c,[45,5,80,-13,107,-43,106,-19,98,-9,104,-11,99,3,91,9,97,9,87,21,62,33,49,29],BRASS,5)
		_shape(c,[66,1,86,-12,103,-33,101,-22,91,-10],LIGHT,0)
		_shape(c,[71,5,93,-7,84,5,96,0,81,12,89,10,69,23],Color("#de6414"),0)
		c.draw_line(Vector2(72,10),Vector2(89,2),LIGHT,2,true)
	c.draw_set_transform(center,0,zoom)

static func _crown(c):
	_shape(c,[-75,-6,-74,-33,-62,-49,-39,-61,42,-57,61,-50,74,-35,76,-11,46,5],Color("#e88815"),5)
	_shape(c,[-71,-34,-59,-48,-39,-58,43,-54,51,-51,32,-42,41,-29],LIGHT,0)
	_shape(c,[-66,-31,39,-24,44,-8,-68,-16],BRASS,0)
	_shape(c,[45,-27,34,-43,53,-53,73,-34,73,-8,46,3],Color("#be4c15"),3)
	for x in [-69,23]:
		var y=-34 if x<0 else -28
		_shape(c,[x,y,x+14,y-19,x+32,y-22,x+18,y+1,x+18,y+30,x,y+29],BRASS,3)
		c.draw_line(Vector2(x+5,y),Vector2(x+16,y-16),LIGHT,4,true)
		_dot(c,Vector2(x+9,y+13),3,LIGHT)
	_shape(c,[-77,-15,46,-7,77,-23,76,-9,46,7,-76,-1],BRASS,4)
	c.draw_line(Vector2(-71,-11),Vector2(42,-4),LIGHT,3,true)
	_shape(c,[-39,-44,-46,-68,-25,-57,-12,-75,2,-56,23,-65,13,-40],BRASS,4)
	_shape(c,[-35,-49,-39,-60,-25,-52,-12,-69,-2,-54,12,-59,6,-52],LIGHT,0)
	_dot(c,Vector2(-12,-52),5,BERRY)
	_shape(c,[-42,-17,-14,-32,14,-14,10,13,-14,29,-39,9],BRASS,4)
	_dot(c,Vector2(-14,-2),18,Color("#b01a3c"))
	_emblem(c,10,Vector2(-14,-2))
	_shine(c,Vector2(42,-31),11)
	_shine(c,Vector2(-50,-45),7)

static func _parcel(c):
	_shape(c,[-77,-4,-78,-39,-53,-54,73,-47,75,-10,47,5],BERRY,5)
	_shape(c,[-74,-38,-53,-51,70,-46,45,-31],Color("#ff6b73"),0)
	_shape(c,[45,-31,74,-47,75,-11,46,3],Color("#881c46"),3)
	_shape(c,[-29,-2,-30,-36,-8,-53,25,-51,2,-34,2,0],FIR,3)
	_shape(c,[-75,-41,-57,-48,65,-40,54,-33,-24,-39,-28,-31,-33,-25,-38,-33,-51,-35,-64,-31,-74,-33],SAIL,2)
	_shape(c,[-78,-15,46,-7,77,-22,76,-8,47,6,-78,-2],FIR,4)
	c.draw_line(Vector2(-74,-11),Vector2(44,-4),Color("#79f0a3"),3,true)
	_shape(c,[-11,-45,-46,-51,-53,-63,-45,-80,-29,-79,-8,-56,14,-81,31,-78,37,-61,27,-48],FIR,4)
	_shape(c,[-20,-54,-42,-59,-41,-72,-33,-70],Color("#054e55"),2)
	_shape(c,[1,-54,15,-73,25,-69,24,-58],Color("#054e55"),2)
	_dot(c,Vector2(-10,-50),10,BRASS)
	var p=Vector2(-14,-3)
	_dot(c,p,22,BRASS)
	_dot(c,p,17,Color("#207d87"))
	for j in 6:
		var d=Vector2.from_angle(j*TAU/6.)
		c.draw_line(p,p+d*14,SAIL,3,true)
		c.draw_line(p+d*7,p+d.rotated(.36)*12,SAIL,2,true)
		c.draw_line(p+d*7,p+d.rotated(-.36)*12,SAIL,2,true)
	_shine(c,Vector2(57,-31),9)

const RelicArt=preload("res://ui/RelicArt.gd")

# Emaliowaną odznakę zachowują tylko pamiątki specjalne.
static func _medal(c,item):
	var p=c.size*.5
	var r=minf(p.x,p.y)*.94
	var tone=Loot.COLORS[item.rank]
	var pts=PackedVector2Array()
	var n=6+item.rank
	for i in 2*n:
		var ray=Vector2.from_angle(i*PI/n-PI*.5)
		pts.append(ray*(49. if i%2==0 else 41.))
	var scale_factor=Vector2.ONE*r/50.
	c.draw_set_transform(p,0,scale_factor)
	c.draw_colored_polygon(pts,tone.darkened(.29))
	c.draw_colored_polygon(Transform2D.IDENTITY.scaled(Vector2(.91,.91))*pts,tone)
	pts.append(pts[0])
	c.draw_polyline(pts,INK,2.7,true)
	var trim=Color("#ffcc52") if item.rank>=3 else Color("#ffecb6")
	_dot(c,Vector2.ZERO,36.,trim)
	_dot(c,Vector2.ZERO,31.,tone.lerp(Color("#fffcec"),.81))
	c.draw_arc(Vector2.ZERO,28,3.54,5.25,18,Color("#ffffffc9"),3,true)
	c.draw_arc(Vector2.ZERO,33.5,.4,2.53,19,Color("#9a41394a"),2.5,true)
	if item.set_id>=0:
		var corner=Vector2(34,26)
		_dot(c,corner,13.4,Color(WOOD[item.set_id]).darkened(.26))
		c.draw_set_transform(p+corner*scale_factor,0,scale_factor*.79)
		_emblem(c,item.set_id,Vector2.ZERO)
	if item.rank>=3:
		c.draw_set_transform(p,0,scale_factor)
		_shine(c,Vector2(-30,-27),6+item.rank*.55)
		if item.rank>=4:_shine(c,Vector2(29,-30),6)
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
		var relic=item.kind=="relic"
		if not relic:c.draw.connect(_medal.bind(c,item))
		var side=minf(c.size.x,c.size.y)*(1.0 if relic else .60)
		var art=TextureRect.new()
		art.texture=RelicArt.texture(item.id)
		art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		art.size=Vector2.ONE*side
		art.position=c.size*.5-art.size*(.50 if relic else .52)
		art.mouse_filter=Control.MOUSE_FILTER_IGNORE
		c.add_child(art)
	return c
