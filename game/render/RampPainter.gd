extends RefCounted
## Konstrukcja, tor i chorągiewki korzystają z profilu kamery.

const FLAG_COLORS = [Color("#ce4033"), Color("#ffe19a"), Color("#289493")]

func _timber(v, a: Vector2, b: Vector2, size: float, wood: Color) -> void:
	v.draw_line(a,b,Color("#183147") if v.f.act == 2 else Color("#54372a"),size+4,true)
	v.draw_line(a,b,wood,size,true)
	var edge=(b-a).orthogonal().normalized()*size*.32
	v.draw_line(a-edge,b-edge,wood.darkened(.27),maxf(2,size*.27),true)
	v.draw_line(a+edge,b+edge,wood.lightened(.34),maxf(2,size*.17),true)
	if v.f.act == 1 and size>=20 and a.distance_to(b)>85:
		var mid=a.lerp(b,.55)
		v.draw_line(a.lerp(b,.26)+edge*.35,mid,wood.darkened(.2),1.6,true)
		v.draw_line(mid-edge*.55,a.lerp(b,.83)-edge*.2,wood.darkened(.21),2.3,true)
		v._oval(mid.x,mid.y+13,3,7,wood.darkened(.26))

# Flagi wiszą w układzie przęseł. Przy oddalaniu kamery nie zmieniają fazy.
func _bunting(v, a: Vector2, b: Vector2, span: int) -> void:
	var last=a
	for i in 12:
		var t=float(i+1)/12
		var point=a.lerp(b,t)+Vector2(0,19*4*t*(1-t))
		v.draw_line(last,point,Color("#4a3830"),2.4,true)
		if i%2==1:
			var start=a.lerp(b,t-1.0/6)+Vector2(0,76*(t-1.0/6)*(1.0-t+1.0/6))
			var tip=(point+start)*.5+Vector2(4,27)
			var col=FLAG_COLORS[(i/2+span)%3]
			if v.f.act==2:col=Color("#92f7ff") if i==3 else Color("#ff8634") if i==5 else Color("#1b6999")
			v._poly([start.x,start.y,point.x,point.y,tip.x,tip.y],col,Color("#573928"),1.5)
			v._poly([last.x,last.y,point.x-1,point.y+2,tip.x,tip.y-2],col.darkened(.17))
			v.draw_line(start.lerp(tip,.14),point.lerp(tip,.14),Color("#fff8cf9f"),2,true)
		last=point

func paint(v) -> void:
	var zoom: float = v.camera.track_zoom
	var length: float = v.camera.ramp_length
	var lip: float = v.camera.ramp_lip
	if lip*zoom< -195 or lip>length+1530/zoom or v.camera.rail(0)*zoom>960:return
	var scale_track := Vector2.ONE*zoom
	v.draw_set_transform(Vector2.ZERO,0,scale_track)
	# Stalowa kratownica wyprawy korzysta z tych samych wymiarów co drewniana.
	var steel: bool = v.f.act == 2
	var beam=Color("#183147") if steel else Color("#69452f")
	var frame=Color("#4385ac") if steel else Color("#c98548")
	var brace=Color("#2a638f") if steel else Color("#9a5d35")
	var diagonal=Color("#76bed6") if steel else Color("#d49c60")
	var edge=Color("#d3ffff") if steel else Color("#ffe5aa")
	var start_x := lip - length
	var y0=v.camera.rail(0)
	var spans := ceili(length/138.0)
	var lower: float = (v.ground - 7) / zoom
	# Podwójne belki i stężenia. Nie rysuj odległych przęseł poza kadrem.
	for j in spans+1:
		var t := float(j)/spans
		var x := start_x+length*t
		if (x+140)*zoom< -88 or x*zoom>1380:continue
		var y: float = v.camera.rail(t)
		if y>lower:continue
		if j<spans:
			var dest=x+length/spans
			var right: float = v.camera.rail(float(j+1)/spans)
			var rows := clampi(ceili((lower-minf(y,right))/202.0),1,16)
			for k in rows:
				var top=lerpf(y+30,lower,float(k)/rows)
				var bot=lerpf(y+30,lower,float(k+1)/rows)
				var rt=lerpf(right+30,lower,float(k)/rows)
				var rb=lerpf(right+30,lower,float(k+1)/rows)
				if minf(top,rt)*zoom>810:break
				_timber(v, Vector2(x,top),Vector2(dest,rb),12,brace)
				_timber(v, Vector2(x,bot),Vector2(dest,rt),11,diagonal)
				if k>0:_timber(v, Vector2(x,top),Vector2(dest,rt),13,frame)
		_timber(v, Vector2(x,y+21),Vector2(x,lower),23,frame)
		if j<spans and j%2==0 and y<lower-119:
			var next_y=v.camera.rail(float(j+1)/spans)
			if next_y<lower-119:_bunting(v, Vector2(x,y+47),Vector2(x+length/spans,next_y+47),j)
		v._box(x-15,y+39,30,17,Color("#556572"),v.DARK,2)
		v._line(x-13,y+42,x+13,y+42,Color("#c6d9cd"),3)
		v._dot(x,y+47,4,Color("#dfce98"),v.DARK)
		v._box(x-23,lower-12,46,16,Color("#91aebe") if steel else Color("#8b7461"),v.DARK,2)
		v._line(x-20,lower-9,x+19,lower-9,edge,2.5)
		if steel and lower-y>137:
			# Identyfikacja stalowych filarów z daleka.
			for n in 3:
				var sy=y+68+13*n
				v._poly([x-9,sy,x+9,sy-7,x+9,sy+1,x-9,sy+8],Color("#ffbe46"))
	# Chorągiewka w miejscu startu i obrotowy rękaw na progu.
	if start_x*zoom> -199:
		v.draw_set_transform(Vector2(start_x,y0)*zoom,v.camera.slope(0),scale_track)
		v._box(-118,0,120,31,frame,beam,3)
		v._line(-118,4,0,4,edge if steel else Color("#ffe3a2"),6)
		v.draw_set_transform(Vector2.ZERO,0,scale_track)
		var tx=start_x-80
		_timber(v, Vector2(tx,y0-54),Vector2(tx,y0+51),14,frame)
		_timber(v, Vector2(tx,y0+43),Vector2(start_x,y0+109),11,frame)
		v._line(tx,y0-92,tx,y0+17,beam,6)
		v._poly([tx,y0-89,tx-68,y0-86,tx-51,y0-67,tx-71,y0-48,tx,y0-50],v.RED,v.DARK)
		v._poly([tx-3,y0-85,tx-55,y0-83,tx-44,y0-72,tx-4,y0-79],Color("#ff9981"))
		v._poly([tx-3,y0-57,tx-49,y0-65,tx-63,y0-51,tx-3,y0-53],Color("#ad332d"))
		v._dot(tx,y0-94,7,Color("#ffd065"),v.DARK)
		v._dot(tx+1,y0-96,3,Color("#fffbba"))
	var end=v.camera.rail(1)
	if lip*zoom<1490 and end*zoom<1050:
		v._line(lip-14,end-175,lip-14,end+16,beam,6)
		v._dot(lip-14,end-174,6,Color("#ffd156"),v.DARK)
		v.draw_set_transform(Vector2(lip-14,end-165)*zoom,-.095+.074*sin(v.clock*6),scale_track)
		v._poly([0,-20,91,-8,91,9,0,20],Color("#c64636"),v.DARK,2)
		for j in [17,53]:
			var r=19-j*.119
			v._poly([j,-r,j+17,2-r,j+17,r-2,j,r],v.WHITE)
		v._poly([1,4,89,3,89,8,1,18],Color("#6f283f60"))
		v._line(3,-14,86,-6,Color("#ffe5b8b2"),4)
		v._oval(0,0,6,21,v.DARK)
		v._oval(0,0,4,19,Color("#fbc770"))
		v._oval(-1,0,2.9,17,Color("#862f2b"))
		v.draw_set_transform(Vector2.ZERO,0,scale_track)
	var n := ceili(length/37.0)
	for i in n:
		var a := start_x+length*i/n
		if (a+38)*zoom< -76 or a*zoom>1356:continue
		var b := start_x+length*(i+1)/n
		var y: float = v.camera.rail(float(i)/n)
		var y2: float = v.camera.rail(float(i+1)/n)
		var paint=Color("#d79555") if i%2 else Color("#c37b40")
		if steel:
			paint=Color("#239ad2") if i%2 else Color("#1478ac")
			if i>=n-5:paint=Color("#075686") if i%2 else Color("#f4ffff")
		elif i>=n-5:paint=Color("#bd4832") if i%2 else Color("#fff1c8")
		v._poly([a,y,b,y2,b,y2+33,a,y+33],paint,beam,1.8)
		v._line(a,y+5,b,y2+5,edge,7)
		v._line(a,y,b,y2,beam,3)
		v._poly([a,y+26,b,y2+26,b,y2+32,a,y+32],Color("#5e301e69"))
		v._line(a,y+32,b,y2+32,beam,3)
		v._line(a,y+10,b,y2+10,Color("#a552364a"),2.2)
		v._dot((a+b)*.5,(y+y2)*.5+19,4.2,Color("#839594"),v.DARK,1.5)
		v._dot((a+b)*.5+1,(y+y2)*.5+18,2,Color("#fff8cb"))
	v._reset()
