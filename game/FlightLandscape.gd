extends RefCounted

# Każdy obiekt stoi na własnym metrze trasy. Odległość od kamery
# zmienia prędkość przesuwania warstwy, a nie skalę poszczególnych domów.
const DATA = preload("res://Data.gd")
const DENSITY = 26.0
const CENTER = 500.0
var position_m := 0.0
var offset := 0.0
var start := 0.0
var end := 0.0
var south := false
var horizon := 0.0
var lift := 0.0

func locate(v):
	position_m = v.f.x/v.dist_scale
	offset = v.origin-CENTER
	south = v.f.act==2
	if south:
		start = -INF
		end = v.f.goal*DATA.ICE_START/v.dist_scale if v.f.foes.is_empty() else -INF
	else:
		start = DATA.SEA_START
		end = DATA.SEA_END
	lift = v.rise
	horizon = 512.0+lift*.105

func project(m:float, rate:float):
	return CENTER + (offset+(m-position_m)*DENSITY)*rate

func meter(x:float, rate:float):
	return position_m+((x-CENTER)/rate-offset)/DENSITY

func _cells(spacing:float,rate:float,pad=240.0):
	return range(floori(meter(-pad,rate)/spacing),ceili(meter(1280.0+pad,rate)/spacing)+1)

func _sea_at(m:float,width:float):
	if south:return 1.0-smoothstep(end-width,end+width,m) if is_finite(end) else 0.0
	return smoothstep(start-width,start+width,m)-smoothstep(end-width,end+width,m)

func _ridge(v,rate:float,y:float,amp:float,width:float,drop:float,col:Color,seed:float):
	if y-amp*1.6>806:return
	var pts=PackedVector2Array()
	for x in range(-16,1312,16):
		var m=meter(x,rate)
		var a=m*rate*.136+seed
		var deep=_sea_at(m,width)
		var crest=y+amp*(sin(a)+.39*cos(a*2.7))*(1.0-deep)+drop*deep
		pts.append(Vector2(x,crest))
	v.draw_polyline(pts,col.darkened(.10),1.5,true)
	pts.append(Vector2(1296,1800))
	pts.append(Vector2(-16,1800))
	v.draw_colored_polygon(pts,col)

func paint(v):
	locate(v)
	if horizon>1150:return
	var ochre=v.desert
	var ice=v.polar
	var tint=Color("#a3c5b8").lerp(Color("#dbb37f"),ochre).lerp(Color("#bbd6e5"),ice)
	_ridge(v,.053,463+lift*.085,38+ochre*26,310,134,tint,4)
	_ridge(v,.099,503+lift*.104,32+ice*44,208,108,Color("#88b6a0").lerp(Color("#efc68b"),ochre).lerp(Color("#9bc4de"),ice),.4)
	if not south:
		for i in _cells(178,.132):
			var m=i*178.0
			if m<4510 or m>5800:continue
			var x=project(m,.132)
			var y=545+lift*.14
			var hh=93+126*v._rand(i+43)
			v._poly([x-148,y,x,y-hh,x+136,y],Color("#e4b779"),Color("#c49b64"),1.8)
			v._poly([x,y-hh,x+136,y,x+44,y],Color("#bd8954"))
	_water(v)
	if not south:_harbour(v)
	if horizon<804:_yachts(v)
	var mid=Color("#b2cc85").lerp(Color("#efcf8e"),ochre).lerp(Color("#acd2e6"),ice)
	if south:mid=Color("#a9ccda").lerp(Color("#def1f7"),ice)
	_ridge(v,.201,529+lift*.169,19,130,454,mid,1.3)
	if not south:_fields(v)
	_ridge(v,.375,580+lift*.32,18,72,318,Color("#e0d778").lerp(Color("#eac282"),ochre).lerp(Color("#c5dfea"),ice),4)
	_ridge(v,.556,619+lift*.54,19,29,270,Color("#abc86d").lerp(Color("#e6bc7c"),ochre).lerp(Color("#b4d7e8"),ice),8)
	if v.ground>1090:return
	_verge(v)
	if v.ground<=846:_surface(v)

func _water(v):
	if horizon>=804:return
	# Woda pozostaje za lądem. Zbocza odsłaniają ją w różnych miejscach
	# zależnie od głębi planu, a linia styku z graczem jest osobną warstwą.
	var opacity=1.0 if south else smoothstep(1310,1660,position_m)-smoothstep(4390,4640,position_m)
	if opacity<=0.0:return
	var blue=Color("#72becd").lerp(Color("#457896"),v.polar)
	var deep=Color("#257c9d").lerp(Color("#254869"),v.polar)
	v._grad(horizon,520,Color(blue,opacity),Color(deep,opacity))
	v._line(0,horizon,1280,horizon,Color(blue.lightened(.42),opacity),2)
	for i in range(41):
		var d=v._rand(24+i)
		var x=fposmod(v._rand(28+i)*1460-v.travel*(.115+.28*d),1460.0)-100
		var y=horizon+5+147*d+sin(2.1*v.clock+63*i)*2
		v._line(x,y,x+6+v._rand(i+8)*74,y,Color(.87,.99,1,.46*opacity),1.2+d)

func _yachts(v):
	for i in _cells(111,.284):
		var m=111.0*i+v._rand(i+94)*37
		if m<start-32 or m>end+32:continue
		var x=project(m,.284)
		var y=horizon+46+v._rand(i+48)*52+lift*.095+4*sin(1.7*v.clock+i)
		var s=.38+.31*v._rand(32+i)
		if south and v._rand(i+76)<smoothstep(0.13,.53,m*v.dist_scale/v.f.goal):
			v._blit("ice",x-160*s,y-172*s,320*s,200*s)
		else:
			v._move_canvas(x,y,.035*sin(v.clock*1.25+i),s)
			v._blit("yacht",-80,-161,162,177)
			v._reset()
		v._line(x-66*s,y+6,x+72*s,y+6,Color("#d5f3ed"),2.5)
		v._line(x-51*s,y+11,x+26*s,y+11,Color("#d5f3ed"),1.4)

func _harbour(v):
	# Na każdym cyplu stoi jedna latarnia. Jej odbicie ma tę samą
	# współrzędną poziomą niezależnie od kierunku lotu.
	for m in [1685,1815,1934,2077,2490,3030,3620,3934,4120,4300]:
		var x=project(m,.123)
		if x< -270 or x>1550:continue
		var light=m==2077 or m==3934
		var town=m==1815 or m==1934 or m==4120
		var y=horizon+11
		var s=1.0 if light else (.68 if town else .50+v._rand(m)*.31)
		v._move_canvas(x,y,0,s)
		v._poly([-203,0,-169,-15,-108,-25,-72,-58,-36,-60,-23,-73,49,-73,94,-37,116,-40,177,-8,218,0],Color("#8199a0"),Color("#536874"),2.2)
		v._poly([-72,-56,-35,-58,-20,-71,24,-71,3,-54,-9,-18,-40,-7,-96,-3,-71,-30],Color("#627f8d"))
		v._poly([31,-71,49,-71,91,-35,118,-37,162,-7,68,-9,65,-40],Color("#a0b0aa"))
		v._poly([-77,-54,-36,-64,-23,-79,33,-79,63,-68,74,-57,35,-64,-28,-65],Color("#93ac63"),Color("#6c825e"))
		if light:
			v._blit("lighthouse",-53,-255,108,186)
			v._blit("cottage",31,-124,98,71)
			v._dot(0,-222,4.0+1.6*sin(v.clock*2),Color("#fff6b8"))
		if town:
			v._blit("cottage",-135,-121,109,80)
			v._blit("cottage",-43,-172,139,104)
			v._blit("cottage",52,-109,95,70)
		for j in 3:
			var rx=-150.0+sin(j*3+v.clock)*10.0+j*39
			v._line(rx,j*8+5,-rx+13,j*8+5,Color("#517e9477"),5-j)
		v._line(-215,1,212,1,Color("#e2f5ee"),3)
		v._reset()

func _fields(v):
	var y=565+lift*.235
	if y>1080:return
	for i in _cells(19,.246):
		var m=i*19.0
		if m>1960:continue
		var wood=smoothstep(770,1050,m)-smoothstep(1430,1720,m)
		var x=project(m,.246)
		var scale=.33+.35*v._rand(i+78)+wood*.67
		v._tree(x,y,scale,.07+wood*.14)
		v._tree(x+51,y,.30+.49*v._rand(i+6)+wood*.36,wood*.14)
	for i in _cells(255,.232):
		var m=255*i
		if m>830:continue
		var x=project(m-46,.232)
		v._blit("barn",x-90,y-128,194,137)
		if m<785:v._mill(project(m+84,.232),y+3,.65)
	for m in [1505,1632,1742,1905,1972]:
		var x=project(m,.247)
		if x< -200 or x>1450:continue
		v._blit("cottage",x-73,y-103,150,108)
		if m==1742 or m==1972:v._blit("cottage",x+53,y-78,116,83)
	if v.ground>900:return
	for i in _cells(75,.504):
		var m=75*i
		if m<2000:continue
		if m>2150 and m<3820 and i%3==0:
			var x=project(m,.504)
			var b=618+lift*.433+3*sin(v.clock*2+i)
			v._move_canvas(x,b,.066*sin(v.clock*2.3+i))
			v._poly([-16,-21,16,-21,10,0,-10,0],Color("#c95742"),v.DARK)
			v._box(-9,-16,18,5,v.WHITE)
			v._line(0,-21,0,-36,v.DARK,3)
			v._dot(0,-37,4,Color("#ffcf65"),v.DARK)
			v._reset()
			v._line(x-23,b+1,x+20,b+1,v.WHITE,2.4)

func _verge(v):
	var ground=v.ground
	if not south:
		for i in _cells(38,.685):
			var m=i*38+8*v._rand(i+209)
			if m>1820:continue
			var x=project(m,.685)
			var size=.59+.53*v._rand(i+92)
			v._blit("poplar",x-55*size,ground-25-215*size,110*size,220*size)
			if v._rand(11+i)>.51:
				v._blit("poplar",x+17*size,ground-26-148*size,76*size,151*size)
		if ground<899:
			for i in _cells(5,.76,134):
				var m=i*5
				if m>1160 or (m>840 and m<1030):continue
				v._move_canvas(project(m,.76),ground-14,0,.81)
				v._poly([-3,0,-8,-65,8,-66,13,0],Color("#c49e63"),Color("#8e7c56"))
				for j in [17,47]:
					v._poly([4,-j,122,-j-2,122,-j+9,4,-j+11],Color("#d4af75"),Color("#8e7c56"))
				v._reset()
		for i in _cells(34,.62):
			var m=34*i
			if m<4300 or m>6040:continue
			var x=project(m,.62)
			var size=.43+v._rand(i+42)*.66
			var palm=m>5880
			var h=(250 if palm else 210)*size
			v._blit("palm" if palm else "cactus",x,ground-12-h,176*size,h)
	else:
		for i in _cells(39,.55):
			var m=39*i
			if m<end:continue
			var size=.52+v._rand(89+i)*.76
			v._blit("ice",project(m,.55)-160*size,ground-173*size,320*size,200*size)

func bounds(v):
	if south:
		return Vector2(0,clampf(v._target_x(end*v.dist_scale),0,1280) if is_finite(end) else 0.0)
	return Vector2(clampf(v._target_x(start),0,1280),clampf(v._target_x(end),0,1280))

func _surface(v):
	var y=v.ground-10
	var wet=bounds(v)
	var upper=Color("#a6cc60").lerp(Color("#ebb95d"),v.desert).lerp(Color("#a3c969"),v.oasis)
	var lower=Color("#6b9f5d").lerp(Color("#cb783f"),v.desert).lerp(Color("#dfa348"),v.oasis)
	if south:
		upper=Color("#ecfafd")
		lower=Color("#a2cde6")
	var wave=Color("#519fb6").lerp(Color("#53889c"),v.polar)
	var deep=Color("#206e95").lerp(Color("#264368"),v.polar)
	if wet.x>0 or wet.y<1280:v._grad(y,233,upper,lower)
	if wet.y>wet.x:
		var pts=PackedVector2Array([Vector2(wet.x,y),Vector2(wet.y,y),Vector2(wet.y,y+230),Vector2(wet.x,y+230)])
		v.draw_polygon(pts,PackedColorArray([wave,wave,deep,deep]))
	var start_m=position_m-v.origin/v.scale_x
	var last_m=start_m+1280/v.scale_x
	for i in range(floori(start_m/3)-1,ceili(last_m/3)+1):
		var m=i*3.0
		var x=v._target_x(m*v.dist_scale)
		var width=3*v.scale_x
		var water=m+1.5>start and m+1.5<end
		var bank=not south and (absf(m-start)<4.0 or absf(m-end)<4.0)
		var grass=not south and (m<1950 or m>5860)
		v._move_canvas(x,y)
		if grass:
			v._poly([-1,1,0,-2,21,0,20,-11,34,0,49,-18,45,-3,62,-8,width,-2,width+1,5,-1,5],upper)
			v._poly([-1,-2,21,0,20,-11,34,0,49,-18,45,-3,62,-8,width,-2],v.CLEAR,Color("#527840"),1.7)
			if v._rand(705+i)>.61:
				var pos=32+v._rand(i)*127
				v._line(46,pos+13,45,pos,Color("#5c8449"),2)
				for k in range(5):v._dot(45+cos(k*TAU/5.0)*5,pos+sin(k*TAU/5.0)*5,3.8,v.WHITE)
				v._dot(45,pos,3.6,Color("#f4b132"))
		elif not bank:
			var wy=4*sin(i+v.clock*2.6) if water else 0.0
			v._poly([0,5,0,-1,20,wy-4,38,-2,58,wy-1,width,-1,width,5],wave if water else upper)
			v._poly([0,-1,20,wy-4,38,-2,58,wy-1,width+1,-1],v.CLEAR,v.WHITE if water else lower,2.0)
		if not bank:
			var h=31+v._rand(55+i)*130
			v._line(-18,h,29*v._rand(i+66),h-2,Color(v.WHITE,.46),2.3)
			v._line(4,h+7,27*v._rand(i+44),h+7,Color(deep if water else lower,.48),1.9)
		v._reset()
	if south:return
	for m in [start,end]:
		var x=v._target_x(m)
		if x< -220 or x>1500:continue
		v._move_canvas(x,y)
		var d=1 if m==start else -1
		v._poly([-141*d,-1,-50*d,-9,0,-1,18*d,135,0,196,-88*d,168],Color("#ebc976"))
		v._poly([0,-2,20*d,26,4*d,61,23*d,117,6*d,179],v.CLEAR,Color("#fff9d7"),10)
		for j in 4:
			v._oval((-23-j*18)*d,12+(j%3)*16,13+j*3,8,Color("#957b5e"))
			v._oval((-24-j*18)*d,9+(j%3)*16,12+j*3,6,Color("#b8ab87"))
		v._reset()

func prepare(v):
	v._svg("cottage",151,110,"""
	<path d="M9 49L45 16L98 31L141 43V100H9Z" fill="#eed8ac" stroke="#525b5d" stroke-width="2.5"/>
	<path d="M85 50L113 18L141 44V101H85Z" fill="#fff3cd" stroke="#53616a" stroke-width="2"/>
	<path d="M23 27V7H35V32Z" fill="#c96546"/><path d="M20 6H38V12H20Z" fill="#cc8564"/>
	<path d="M2 50L32 16H114L84 51Z" fill="#438793" stroke="#3a555e" stroke-width="3"/>
	<path d="M5 45L33 13H114L146 48" stroke="#d36745" stroke-width="8"/>
	<path d="M14 37L89 38M24 25H100" stroke="#d2e0cd" stroke-width="2"/>
	<path d="M96 99V66H109V99ZM120 60H133V77H120ZM19 63H33V80H19ZM50 63H65V80H50Z" fill="#467584" stroke="#a67851" stroke-width="3"/>
	<path d="M6 97H86V103H6ZM84 97H144V103H84Z" fill="#97694c"/>
	<circle cx="113" cy="45" r="7" stroke="#50656e" fill="#80b4c6"/>
	""")
