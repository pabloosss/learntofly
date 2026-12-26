extends RefCounted

# Wszystkie warstwy korzystają z jednej współrzędnej trasy. Punkty profilu,
# odcień zbocza i gatunek drzewa zależą od miejsca, nie od pozycji gracza.
const DATA = preload("res://Data.gd")
const DENSITY = 38.0
# Obiekty na jednym zboczu dzielą z nim przesunięcie kamery.
const FARM = .232
const GROVE = .361
const VERGE = .56
const CENTER = 500.0
const STEP = 24.0
const SAMPLES = 57
# Kolejno od horyzontu po wierzch i spód ziemi.
const MEADOW = [Color("#9bcabd"),Color("#63a997"),Color("#8fc457"),Color("#d3da5d"),Color("#85bf58"),Color("#91c04b"),Color("#43895a")]
const WHEAT = [Color("#aac7ad"),Color("#98b786"),Color("#cdd980"),Color("#f8d365"),Color("#efba54"),Color("#afcb62"),Color("#799d56")]
const FOREST = [Color("#8fb5ae"),Color("#729e91"),Color("#619679"),Color("#6ca768"),Color("#519665"),Color("#83bb66"),Color("#34745a")]
const COAST = [Color("#a3c5b8"),Color("#88b6a0"),Color("#adc98d"),Color("#dedf85"),Color("#abc86d"),Color("#91c04b"),Color("#709d57")]
const CHALK = [Color("#a1baae"),Color("#9ab59d"),Color("#d8c49b"),Color("#b0bb7a"),Color("#a4b570"),Color("#bcc578"),Color("#91795e")]
const SAND = [Color("#e2b87d"),Color("#d79164"),Color("#f1c778"),Color("#e69f56"),Color("#f8cd76"),Color("#f2c161"),Color("#c56839")]
const GARDEN = [Color("#edc68d"),Color("#deaf71"),Color("#bec576"),Color("#8cbe70"),Color("#64a877"),Color("#afcf6a"),Color("#548e5f")]
const FROST = [Color("#9dbbd2"),Color("#7296b4"),Color("#bddfeb"),Color("#92bfdb"),Color("#c8e7f2"),Color("#ecfafd"),Color("#a2cde6")]
var position_m := 0.0
var offset := 0.0
var start := 0.0
var end := 0.0
var south := false
var horizon := 0.0
var lift := 0.0
var faces := PackedInt32Array()
var points := PackedVector2Array()
var fill := PackedColorArray()
var line := PackedVector2Array()
var edge := PackedColorArray()

func _init():
	points.resize(2*SAMPLES)
	fill.resize(2*SAMPLES)
	line.resize(SAMPLES)
	edge.resize(SAMPLES)
	for k in range(2,2*SAMPLES,2):
		faces.append_array(PackedInt32Array([k-2,k-1,k,k,k-1,k+1]))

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
	# Z bliska plany uciekają w dół razem z kamerą. W miarę wznoszenia
	# patrzymy coraz dalej, więc ich ruch maleje płynnie do 35% tempa.
	# Nie zmieniamy skali, położenia wzdłuż trasy ani poziomu kolizji.
	var rise=maxf(0.0,v.rise)
	lift = rise*(.35+.65/(1.0+rise/490.0))
	horizon = 512.0+lift*.105

func project(m:float, rate:float):
	return CENTER + (offset+(m-position_m)*DENSITY)*rate

func meter(x:float, rate:float):
	return position_m+((x-CENTER)/rate-offset)/DENSITY

# Margines obejmuje cały rysunek, jego losowe przesunięcie i animację.
# Kotwice młynów nie są już obliczane z widoczności sąsiedniej stodoły.
func _cells(spacing:float,rate:float,pad:float=240.0):
	return range(floori(meter(-pad,rate)/spacing),ceili(meter(1280.0+pad,rate)/spacing)+1)

func _sea_at(m:float,width:float):
	if south:return 1.0-smoothstep(end-width,end+width,m) if is_finite(end) else 0.0
	return smoothstep(start-width,start+width,m)-smoothstep(end-width,end+width,m)

func _tone(m:float,j:int)->Color:
	if south:return FROST[j]
	if m<355:return MEADOW[j]
	if m<610:return MEADOW[j].lerp(WHEAT[j],smoothstep(355,610,m))
	if m<750:return WHEAT[j]
	if m<1040:return WHEAT[j].lerp(FOREST[j],smoothstep(750,1040,m))
	if m<1430:return FOREST[j]
	if m<1750:return FOREST[j].lerp(COAST[j],smoothstep(1430,1750,m))
	if m<3740:return COAST[j]
	if m<3990:return COAST[j].lerp(CHALK[j],smoothstep(3740,3990,m))
	if m<4280:return CHALK[j]
	if m<4760:return CHALK[j].lerp(SAND[j],smoothstep(4280,4760,m))
	if m<5730:return SAND[j]
	return SAND[j].lerp(GARDEN[j],smoothstep(5730,5970,m))

func _profile(m:float,rate:float,amp:float,width:float,drop:float,seed:float):
	var a=m*rate*.136+seed
	var deep=_sea_at(m,width)
	var swell=sin(a)+.39*cos(a*2.7)
	if not south and m>4200:
		var desert=smoothstep(4200,4690,m)-smoothstep(5710,6080,m)
		swell=lerpf(swell,1.42*sin(a*.89)+.42*sin(a*1.78),desert)
	return amp*swell*(1.0-deep)+drop*deep

func _ridge(v,j:int,rate:float,y:float,amp:float,width:float,drop:float,seed:float):
	if y-amp*1.9>806:return
	# Przesuwamy siatkę razem ze wzgórzem. Nawet przy dużej prędkości
	# załamania linii nie przeskakują pomiędzy próbkami ekranu.
	var span=STEP/(DENSITY*rate)
	var first=floori(meter(0,rate)/span)-1
	for i in SAMPLES:
		var m=(first+i)*span
		var x=project(m,rate)
		var col=_tone(m,j)
		var crest=y+_profile(m,rate,amp,width,drop,seed)
		line[i]=Vector2(x,crest)
		edge[i]=col.darkened(.11)
		points[i*2]=line[i]
		points[i*2+1]=Vector2(x,1600)
		fill[i*2]=col
		fill[i*2+1]=col.darkened(.16)
	RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),faces,points,fill)
	v.draw_polyline_colors(line,edge,1.5,true)

func paint(v):
	locate(v)
	if horizon>1150:return
	_ridge(v,0,.053,442+lift*.085,48,310,134,4)
	_peaks(v)
	_ridge(v,1,.099,457+lift*.108,29,208,158,.4)
	if not south:
		_fieldwork(v,true)
		_valley(v)
	_water(v)
	if not south:_harbour(v)
	_headlands(v)
	if horizon<804:_yachts(v)
	_ridge(v,2,FARM,497+lift*.176,27,130,495,1.3)
	if south:_outposts(v)
	else:
		_fieldwork(v,false)
		_orchards(v)
		_fields(v)
		_dunes(v)
	_ridge(v,3,GROVE,569+lift*.337,20,72,318,4)
	if not south:_groves(v)
	_ridge(v,4,VERGE,618+lift*.626,15,29,270,8)
	_haze(v)
	_verge(v)
	if v.ground<=846:_surface(v)

# Widok na drugą stronę doliny odsłania się za pierwszym grzbietem.
# Paralaksa całej wioski jest zgodna ze zboczem, na którym stoi.
func _valley(v):
	var base=489+lift*.108
	if base>930:return
	for i in _cells(50,.099,255):
		var m=(i+.45)*50.0
		if m>1650:continue
		var x=project(m,.099)
		var y=457+lift*.108+_profile(m,.099,29,208,158,.4)
		var h=49+26*v._rand(i+671)
		v._blit("pinecrest",x-119,y-h+20,238,h,Color("#dae6dab9"))
	for i in _cells(103,.099):
		var m=i*103.0+42*v._rand(i+391)
		if m>1630:continue
		var x=project(m,.099)
		var y=base+_profile(m,.099,29,208,158,.4)+12*v._rand(i+603)
		var forest=m>825 and m<1480
		var s=.16+.08*v._rand(i+91)+(.12 if forest else 0.0)
		var tint=Color("#b7d6debf")
		v._blit("pines",x-130*s,y-245*s,326*s,245*s,tint)
		if forest or i%3!=0:v._blit("pines",x-367*s,y-201*s,270*s,201*s,tint)
		if forest:continue
		if i%3==1:
			v._blit("hamlet",x-129,y-82,219,91,Color("#ebf5edde"))
			continue
		if i%4==0:
			v._blit("barn",x+12,y-50,76,54,Color("#dce8dfcf"))
		else:
			v._blit("cottage",x+13,y-43,61,46,Color("#dce8dfcf"))
			if i%3!=0:v._blit("cottage",x+65,y-32,49,35,Color("#dce8dfcf"))

# Kolory oddalającej się ziemi łagodnie przechodzą w barwę powietrza.
# Warstwa wyjeżdża dołem kadru razem z ostatnią widoczną granią.
func _haze(v):
	if lift<220 or lift>5580:return
	var top=226.0+.048*lift
	var a=.32*smoothstep(220,1900,lift)+.45*smoothstep(1900,3620,lift)
	a*=1.0-smoothstep(4200,5580,lift)
	var tint=Color("#d4f1f3").lerp(Color("#648fb6"),v.polar)
	v._grad(top,800-top,Color(tint,0),Color(tint,a))
	# Smugi przechodzą przed ostatnimi szczytami, gdy chmury są już
	# widoczne w prześwitach. Zachowują położenie po zmianie kierunku.
	for i in _cells(153,.133,300):
		var x=project(i*153.0,.133)
		var y=481+lift*.059+92*v._rand(i+815)
		var s=1.04+.72*v._rand(i+314)
		v._blit("cirrus",x-153*s,y,306*s,41*s,Color(tint,a*.65))

# Na dużej wysokości wciąż widać grzbiet gór za bliższymi zboczami.
func _peaks(v):
	var y=568+lift*.098
	if y>1080:return
	for i in _cells(211,.074,450.0):
		var m=i*211.0
		if south:
			if m<end-610:continue
		elif m<705 or m>1540:continue
		var s=.82+.48*v._rand(i+61)
		var x=project(m,.074)
		v._blit("summit",x-270*s,y-211*s,540*s,211*s,Color("#d0e5f8") if south else Color.WHITE)

func _headlands(v):
	if south:
		if not is_finite(end) or horizon>1030:return
		for i in _cells(130,.137):
			var m=i*130.0
			if m<end-930 or m>end+280:continue
			var x=project(m,.137)
			var s=.52+.67*v._rand(i+278)
			v._blit("ice",x-160*s,horizon+6-174*s,320*s,200*s,Color("#cae6fb"))
		return
	if horizon>1050:return
	for m in [3950,4046,4190,4334,4465]:
		var x=project(m,.151)
		if x< -345 or x>1625:continue
		var s=.75 if m==3950 else (.90 if m==4465 else 1.0)
		var y=horizon+25
		v._blit("arch" if m==3950 or m==4190 else "chalk",x-325*s,y-220*s,650*s,220*s)
	var y=571+lift*.143
	if y>1090:return
	for i in _cells(167,.132,346.0):
		var m=i*167.0
		if m<4470 or m>5770:continue
		var x=project(m,.132)
		var s=.72+.5*v._rand(i+43)
		if i%4==0 or i%4==3:
			v._blit("mesa",x-260*s,y-220*s,520*s,220*s)
		else:
			v._blit("pyramid",x-211*s,y-238*s,422*s,238*s)

func _bay(m:float):
	if south:return 1.0 if is_finite(end) else 0.0
	return smoothstep(1430,1700,m)-smoothstep(4320,4620,m)

func _water(v):
	if horizon>=804 or (south and not is_finite(end)):return
	# Zatoka zaczyna się i kończy za wzgórzami. Jej ostatni fragment
	# odjeżdża poza kadr razem z klifami, niezależnie od kierunku lotu.
	if not south and (meter(1280,.123)<1430 or meter(0,.123)>4620):return
	var blue=Color("#64ccc7").lerp(Color("#457896"),v.polar)
	var deep=Color("#126891").lerp(Color("#254869"),v.polar)
	for i in SAMPLES:
		var x=i*STEP
		var opacity=_bay(meter(x,.123))
		line[i]=Vector2(x,horizon)
		edge[i]=Color(blue.lightened(.42),opacity)
		points[i*2]=line[i]
		points[i*2+1]=Vector2(x,horizon+310)
		fill[i*2]=Color(blue,opacity)
		fill[i*2+1]=Color(deep,opacity)
	RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),faces,points,fill)
	v.draw_polyline_colors(line,edge,2.0,true)
	# Odległy połysk wyznacza horyzont. Im bliżej kamery jest grzbiet fali,
	# tym większe są jego rozmiary i przesunięcie, również podczas nawrotu.
	for depth in 4:
		var rate=.135+.074*depth
		var distance=54.0-depth*5
		var scale_x=.54+.143*depth
		for i in _cells(distance,rate,271):
			var seed=i*17+depth*83
			var m=(i+.70*v._rand(seed))*distance
			var x=project(m,rate)
			var a=_bay(meter(x,.123))
			if a<.01 or x< -246 or x>1526:continue
			var y=horizon+16+depth*39+21*v._rand(seed+48)+sin(v.clock*1.6+seed)*(depth+1)
			var size=scale_x*(.62+.51*v._rand(seed+38))
			var alpha=(.52+.16*sin(v.clock+seed))*a
			var wide=427*size
			v._blit("wavelet",x-wide*.5,y-7*size,wide,29*size,Color(1,1,1,alpha))
	# Krótkie, poziome błyski na wodzie. Słońce nie ciągnie za sobą tafli.
	for i in 23:
		var d=v._rand(24+i)
		var x=CENTER+fposmod(v._rand(28+i)*1780-v.travel*(.135+.26*d),1780.0)-740
		var y=horizon+7+151*d+sin(2.1*v.clock+63*i)*2
		var width=7+v._rand(i+8)*65
		var a=_bay(meter(x,.123))*(.36+.19*sin(i+v.clock*3.1))
		v._line(x,y,x+width,y,Color(.87,.99,1,a),1.3+d)
	# Drugi brzeg ma własne, rzadsze sylwetki. Poprzednio w środkowej
	# części morza pozostawał niemal pusty, jednolity pas.
	if south:return
	for m in [2270,2601,2744,3046,3158,3376,3455,3718]:
		var x=project(m,.074)
		if x< -269 or x>1549:continue
		var z=.57+.62*v._rand(m+4)
		var y=horizon+2.0
		v._blit("isle",x-216*z,y-84*z,432*z,88*z,Color("#dce8e7"))
		if m==2601 or m==3376 or m==3718:
			v._blit("hamlet",x-84*z,y-91*z,155*z,65*z,Color("#d2ebe1"))
		v._line(x-185*z,y+6,x+198*z,y+6,Color("#c1eee5"),1.8)

func _yachts(v):
	for i in _cells(111,.284,430.0):
		var m=111.0*i+v._rand(i+94)*37
		if m<start-32 or m>end+32:continue
		var x=project(m,.284)
		var y=horizon+46+v._rand(i+48)*52+lift*.095+4*sin(1.7*v.clock+i)
		var s=.38+.31*v._rand(32+i)
		var wake=124*s
		v._blit("wavelet",x-wake,y-3,2*wake,12,Color("#eaf5e9d1"))
		v._line(x-wake*.59,y+4,x+wake*.79,y+4,Color("#34688882"),9*s)
		if not south and i%3==0:
			v._blit("trawler",x-129*s,y-140*s,258*s,156*s)
		elif south and v._rand(i+76)<smoothstep(0.13,.53,m*v.dist_scale/v.f.goal):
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
	for m in [1685,1815,1934,2077,2490,2895,3194,3620,3820]:
		var x=project(m,.123)
		if x< -270 or x>1550:continue
		var light=m==2077 or m==3820
		var town=m==1815 or m==1934
		var y=horizon+11
		var s=1.0 if light else (.68 if town else .50+v._rand(m)*.31)
		v._move_canvas(x,y,0,s)
		v._poly([-203,0,-169,-15,-108,-25,-72,-58,-36,-60,-23,-73,49,-73,94,-37,116,-40,177,-8,218,0],Color("#8199a0"),Color("#536874"),2.2)
		v._poly([-72,-56,-35,-58,-20,-71,24,-71,3,-54,-9,-18,-40,-7,-96,-3,-71,-30],Color("#627f8d"))
		v._poly([31,-71,49,-71,91,-35,118,-37,162,-7,68,-9,65,-40],Color("#a0b0aa"))
		v._poly([-77,-54,-36,-64,-23,-79,33,-79,63,-68,74,-57,35,-64,-28,-65],Color("#93ac63"),Color("#6c825e"))
		if light:
			v._poly([39,-59,116,-60,125,-56,132,-32,163,-16,112,-19,101,-36,74,-40],Color("#8da16c"),Color("#6c825e"))
			v._blit("lighthouse",-53,-255,108,186)
			v._blit("cottage",31,-124,98,71)
			v._dot(0,-222,4.0+1.6*sin(v.clock*2),Color("#fff6b8"))
		if town:
			v._poly([-166,-19,-136,-50,-65,-46,-38,-77,89,-79,101,-47,143,-45,164,-17,116,-27,62,-34,27,-59,-18,-61,-50,-34,-127,-37],Color("#8da16c"),Color("#6c825e"))
			v._blit("cottage",-135,-121,109,80)
			v._blit("cottage",-43,-172,139,104)
			v._blit("cottage",52,-109,95,70)
		for j in 3:
			var rx=-150.0+sin(j*3+v.clock)*10.0+j*39
			v._line(rx,j*8+5,-rx+13,j*8+5,Color("#517e9477"),5-j)
		v._line(-215,1,212,1,Color("#e2f5ee"),3)
		v._reset()

func _fields(v):
	var y=536+lift*.176
	if y>1140:return
	for i in _cells(14,FARM):
		var m=i*14.0
		if m>1960 or (m<813 and i%7!=4):continue
		var wood=smoothstep(770,1050,m)-smoothstep(1430,1720,m)
		var x=project(m,FARM)
		var size=.32+.32*v._rand(i+78)+wood*.58
		var z=_farm_y(m)+19
		v._tree(x,z,size,.07+wood*.14)
		v._tree(x+51,z,.30+.49*v._rand(i+6)+wood*.28,wood*.14)
	for m in [-137,12,175,339,504,740]:
		var x=project(m,FARM)
		if x<=-220 or x>=1500:continue
		y=_farm_y(m)+38
		_shade(v,x,y,252)
		if m in [12,339,740]:
			v._blit("silo",x-130,y-162,82,160)
		else:
			v._blit("orchard",x-159,y-91,181,87)
		v._blit("barn",x-90,y-128,194,137)
		v._blit("orchard",x+63,y-42,108,49)
	for m in [84,286,437,558,678,835]:
		var x=project(m,FARM)
		if x<=-164 or x>=1444:continue
		y=_farm_y(m)+34
		_shade(v,x,y,179)
		v._mill(x,y+3,.66 if m<430 else .89)
	for m in [1505,1632,1742,1905,1972]:
		var x=project(m,FARM)
		if x< -208 or x>1450:continue
		y=_farm_y(m)+35
		_shade(v,x,y,155)
		v._blit("cottage",x-73,y-103,150,108)
		if m==1742 or m==1972:v._blit("cottage",x+53,y-78,116,83)
	var b=618+lift*.433
	if b>850:return
	for i in _cells(225,.504,32):
		var m=225*i
		if m<2150 or m>3820:continue
		var x=project(m,.504)
		var by=b+3*sin(v.clock*2+i)
		v._move_canvas(x,by,.066*sin(v.clock*2.3+i))
		v._poly([-16,-21,16,-21,10,0,-10,0],Color("#c95742"),v.DARK)
		v._box(-9,-16,18,5,v.WHITE)
		v._line(0,-21,0,-36,v.DARK,3)
		v._dot(0,-37,4,Color("#ffcf65"),v.DARK)
		v._reset()
		v._line(x-23,by+1,x+20,by+1,v.WHITE,2.4)

func _dunes(v):
	var y=536+lift*.176
	if y>1112:return
	for m in [4450,4550,4685,4900,5100,5260,5580,5690]:
		var x=project(m,FARM)
		y=_farm_y(m)+41
		if x< -180 or x>1460:continue
		v._blit("mesa",x-154,y-128,309,131,Color("#f9dcc4"))
	for m in [5792,6035,6314]:
		var x=project(m,FARM)
		y=_farm_y(m)+39
		if x< -240 or x>1520:continue
		v._blit("palace",x-202,y-214,404,217)
	for i in _cells(31,FARM):
		var m=i*31.0
		if m<5720:continue
		var s=.44+.28*v._rand(i)
		v._blit("palm",project(m,FARM)-88*s,_farm_y(m)+43-231*s,176*s,250*s,Color("#c7dca8"))

func _groves(v):
	var y=598+lift*.337
	if y<878:
		for i in _cells(21,GROVE):
			var m=(i+.65*v._rand(i+208))*21
			if m>2050 and m<3980:continue
			var x=project(m,GROVE)
			var mark=_grove_y(m)+12+v._rand(i+7)*24
			var s=.35+v._rand(i+117)*.54
			v._blit("tussocks",x-129*s,mark,258*s,42*s,Color("#ffffffa2"))
	if y>1210:return
	for i in _cells(37,GROVE,304):
		var m=i*37.0+v._rand(i+316)*11
		if m>810:continue
		var x=project(m,GROVE)
		y=_grove_y(m)+33
		if posmod(i,5) in [0,2]:
			for j in 3:
				var p=m+(j-1)*6.5
				var xx=project(p,GROVE)
				var yy=_grove_y(p)+25+v._rand(i-j)*14
				var scale_w=.36+v._rand(i+j*3)*.21
				_shade(v,xx,yy,136*scale_w)
				v._blit("sheep",xx-65*scale_w,yy-83*scale_w,130*scale_w,98*scale_w)
			continue
		var s=.52+.35*v._rand(i+130)
		_shade(v,x,y,176*s)
		v._blit("hay",x-82*s,y-100*s,164*s,101*s)
		if i%4==2:v._blit("hay",x+44*s,y-66*s,108*s,67*s)
	for i in _cells(19,GROVE):
		var m=i*19.0
		if m<830 or m>1640:continue
		var t=smoothstep(820,1040,m)-smoothstep(1420,1650,m)
		var x=project(m,GROVE)
		y=_grove_y(m)+44
		var s=.40+(.17+.52*t)*v._rand(i+12)
		_shade(v,x,y-4,328*s)
		v._blit("pines",x-163*s,y-245*s,326*s,245*s,Color("#eaf5e9"))
	for i in _cells(32,GROVE):
		var m=i*32.0
		if m<3960 or m>4570:continue
		var x=project(m,GROVE)
		y=_grove_y(m)+32
		var s=.39+.46*v._rand(i+33)
		v._blit("stones",x-108*s,y-97*s,216*s,97*s)
	var water_y=588+lift*.337
	for m in [5820,5960,6100,6240,6380]:
		var x=project(m,GROVE)
		if x< -624 or x>1904:continue
		v._blit("spring",x-610,water_y-17,1220,74)
		for j in 3:
			var size=.61+.24*v._rand(m+j)
			v._blit("palm",x-546+j*82,water_y+11-235*size,176*size,250*size)

func _outposts(v):
	var y=566+lift*.25
	if y>1020:return
	for i in _cells(249,.254,240):
		var m=i*249.0
		if m<end:continue
		var x=project(m,.254)
		v._blit("station",x-175,y-184,350,189)

func _verge(v):
	# Drzewa i płot stoją na bliższym stoku. Sam tor lotu, rampa
	# i linia brzegu zostają przypięte do fizycznego poziomu ziemi.
	var ground=v.FLOOR_Y+lift*.626
	if ground>1170:return
	if south:
		for i in _cells(39,.55):
			var m=39*i
			if m<end:continue
			var size=.52+v._rand(89+i)*.76
			v._blit("ice",project(m,.55)-160*size,ground-173*size,320*size,200*size)
		return
	for i in _cells(26,VERGE,345):
		var m=i*26+6*v._rand(i+209)
		if m>1820:continue
		ground=_edge_y(m)+48
		var x=project(m,VERGE)
		var size=.58+.44*v._rand(i+92)
		_shade(v,x,ground-20,113*size)
		if m>875 and m<1530:
			v._blit("pines",x-163*size,ground-9-245*size,326*size,245*size,Color("#bbcfbf"))
		else:
			v._blit("poplar",x-55*size,ground-25-215*size,110*size,220*size)
			if i%3==1:
				v._blit("orchard",x-125*size,ground-115*size,211*size,97*size)
			elif v._rand(11+i)>.51:
				v._blit("poplar",x+17*size,ground-26-148*size,76*size,151*size)
	ground=v.FLOOR_Y+lift*.626
	if ground<899:
		_fence(v,ground)
	for i in _cells(19,VERGE):
		var m=i*19.0
		if (m>840 and m<1580) or (m>2080 and m<3940) or m>4680:continue
		ground=_edge_y(m)+44
		var x=project(m,VERGE)+83*v._rand(i+210)
		var s=.60+.46*v._rand(i+40)
		if m<840:
			if i%4==2:v._blit("orchard",x-60*s,ground-93*s,159*s,83*s)
			else:v._blit("flowers",x-67*s,ground-8-72*s,116*s,74*s)
		else:v._blit("stones",x-85*s,ground-9-75*s,170*s,77*s)
	for i in _cells(34,VERGE):
		var m=34*i
		if m<4450:continue
		ground=_edge_y(m)+47
		var x=project(m,VERGE)-65*v._rand(i+24)
		var size=.43+v._rand(i+42)*.66
		var palm=m>5780
		var h=(250 if palm else 210)*size
		v._blit("palm" if palm else "cactus",x,ground-12-h*.94,176*size,h)


# Stałe, nierówne odstępy. Jednakowe przęsła przy szybkim locie dawały
# efekt koła wozu, jakby płot zwalniał lub kręcił się wstecz.
func _post(v,i):
	return 4.3*i+1.65*(v._rand(i+815)-.5)

func _fence(v,_ground):
	# Krótkie odcinki pomiędzy miedzami. Płot podąża za zboczem
	# i nie kreśli przez całą planszę powtarzalnej, poziomej kreski.
	var motion=smoothstep(23,64,v.camera_speed)
	var wood=Color("#daa770")
	var stroke=Color("#996d47").lerp(wood,.63*motion)
	for i in _cells(4.3,VERGE,220):
		var m=_post(v,i)
		if m>845 or posmod(i+3,17)>8:continue
		var x=project(m,VERGE)
		var next=_post(v,i+1)
		var span=project(next,VERGE)-x
		var cap=30+13*v._rand(i+449)
		var base=_edge_y(m)+31
		var slope=_edge_y(next)-_edge_y(m)
		var tint=wood.darkened(.07*v._rand(i+322))
		v._move_canvas(x,base)
		if posmod(i+3,17)<8 and next<=845:
			for j in [11,25]:
				v._poly([0,-j,span,-j+slope,span,-j+6+slope,0,-j+6],tint,stroke,1.3)
		v._poly([-3,0,-5,-cap+4,0,-cap,5,-cap+4,5,0],tint.darkened(.09),stroke,1.4)
		v._reset()

func bounds(v):
	if south:
		return Vector2(0,clampf(v._target_x(end*v.dist_scale),0,1280) if is_finite(end) else 0.0)
	return Vector2(clampf(v._target_x(start),0,1280),clampf(v._target_x(end),0,1280))

func _surface(v):
	var y=v.ground-10
	var wet=bounds(v)
	var wave=Color("#4ac5c0").lerp(Color("#53889c"),v.polar)
	var deep=Color("#18578a").lerp(Color("#264368"),v.polar)
	if wet.x>0 or wet.y<1280:
		# Każdy punkt podłoża zabiera ze sobą swój kolor, również po nawrocie.
		for i in SAMPLES:
			var x=i*STEP
			var m=position_m+(x-v.origin)/v.scale_x
			points[i*2]=Vector2(x,y)
			points[i*2+1]=Vector2(x,y+233)
			fill[i*2]=_tone(m,5)
			fill[i*2+1]=_tone(m,6)
		RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),faces,points,fill)
	if wet.y>wet.x:
		var pts=PackedVector2Array([Vector2(wet.x,y),Vector2(wet.y,y),Vector2(wet.y,y+230),Vector2(wet.x,y+230)])
		v.draw_polygon(pts,PackedColorArray([wave,wave,deep,deep]))
	if wet.y-wet.x>2:
		v._line(wet.x,y+3,wet.y,y+3,Color("#dcfff6ac"),4)
	var start_m=position_m-v.origin/v.scale_x
	var last_m=start_m+1280/v.scale_x
	for i in range(floori(start_m/3)-1,ceili(last_m/3)+1):
		var m=i*3.0
		var x=v._target_x(m*v.dist_scale)
		var width=3*v.scale_x
		var water=m+1.5>start and m+1.5<end
		var bank=absf(m-start)<4.0 or absf(m-end)<4.0
		var upper=_tone(m,5)
		var lower=_tone(m,6)
		var grass=not south and (m<1950 or m>5860 or (m>3970 and m<4370))
		v._move_canvas(x,y)
		if grass:
			# Źdźbła zmieniają położenie, wielkość i liczbę w kolejnych
			# fragmentach trasy. W pędzie zmniejsza się kontrast detalu.
			var seed=i*31
			var soft=smoothstep(21,69,v.camera_speed)
			var outline=Color("#60944a").lerp(upper,soft*.74)
			var w=width
			var rim=[-1,-1]
			var count=1+int(v._rand(seed+19)*2)
			for k in count:
				var pos=w*(k+.28+.42*v._rand(seed+k+5))/count
				var h=(3+10*v._rand(seed+k+10))*(1.0-soft*.31)
				var lean=(v._rand(seed+k+15)-.5)*11
				rim.append_array([pos-7,-1,pos+lean,-h,pos+5,-1])
			rim.append_array([w+1,-1])
			v._poly(rim+[w+1,4,-1,4],upper)
			v._poly(rim,v.CLEAR,outline,1.7)
			if i%3==0:
				v._blit("tussocks",0,10+36*v._rand(i+222),329,54,Color(1,1,1,.75-.39*soft))
			if v._rand(705+i)>.82:
				var pos=32+v._rand(i)*127
				var dx=12+v._rand(i+379)*(.8*w)
				v._line(dx,pos+13,dx,pos,Color("#5c8449"),2)
				for k in range(5):v._dot(dx+cos(k*TAU/5.0)*5,pos+sin(k*TAU/5.0)*5,3.8,v.WHITE)
				v._dot(dx,pos,3.6,Color("#f4b132"))
		elif not bank:
			var wy=4*sin(i+v.clock*2.6) if water else 0.0
			var crest=width*(.28+.31*v._rand(i+73))
			v._poly([0,5,0,-1,crest-15,wy-4,crest,-2,crest+17,wy-1,width,-1,width,5],wave if water else upper)
			v._poly([0,-1,crest-15,wy-4,crest,-2,crest+17,wy-1,width+1,-1],v.CLEAR,v.WHITE if water else lower,2.0)
		if water and not bank and i%3==0:
			v._blit("wavelet",-8,12+29*v._rand(i+8),252,28,Color("#ffffffab"))
		if not bank:
			var h=31+v._rand(55+i)*130
			var dx=width*v._rand(i+208)
			v._line(dx-18,h,dx+29*v._rand(i+66),h-2,Color(v.WHITE,.46),2.3)
			v._line(dx+4,h+7,dx+27*v._rand(i+44),h+7,Color(deep if water else lower,.48),1.9)
		v._reset()
	if south:
		if is_finite(end):
			var x=v._target_x(end*v.dist_scale)
			if x> -210 and x<1490:
				v._move_canvas(x,y)
				v._poly([0,0,131,-3,93,12,76,45,24,64,-6,57,-19,35,3,21],Color("#a6d9eb"))
				v._poly([-7,42,-10,86,-6,121,-13,183,16,183,26,44],Color("#a6d9eb"))
				v._poly([-8,3,3,-4,45,0,65,-8,130,0,40,9,-11,11],Color("#ecfafd"))
				v._poly([-7,0,-13,13,5,21,-19,38,-8,86,-14,142],v.CLEAR,v.WHITE,4)
				v._reset()
		return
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

# Sylwetka i wyposażenie planu mają wspólne współrzędne. Odkrycie
# terenu spod bliższego grzbietu odsłania dalszy ciąg pól i ścieżek.
func _farm_y(m):
	return 497.0+lift*.176+_profile(m,FARM,27,130,495,1.3)

func _grove_y(m):
	return 569.0+lift*.337+_profile(m,GROVE,20,72,318,4)

func _edge_y(m):
	return 618.0+lift*.626+_profile(m,VERGE,15,29,270,8)

# Pas zakrzywionych pól podąża za grzbietem. Granice dwóch kolejnych
# łanów używają tego samego wierzchołka. Ziemia nie płynie pod domami.
const PLOTS=[Color("#f6cb5b"),Color("#c8d95b"),Color("#f8af46"),Color("#f7d568"),Color("#9fc65b"),Color("#80b768"),Color("#ecd05f"),Color("#dda856")]
const BANDS=[0.0,.03,.20,.25,.44,.49,.68,.73,.93,1.0]
const PLOT_Y=[0,17,44,74,112,175,280,452]
# Współrzędne wyrenderowanego raz pasa nie zależą od ruchu kamery.
# Bufor ma stały limit nawet przy długim locie za rampę.
var farmland=[{},{}]

func _fieldwork(v,far:bool):
	if south:return
	var y0=457.0+lift*.108 if far else 497.0+lift*.176
	if y0>860:return
	var rate=.099 if far else FARM
	var spacing=39.0 if far else 28.0
	if meter(-430,rate)>980:return
	var cache=farmland[1 if far else 0]
	var count=5 if far else 3
	var first=floori(meter(-300,rate)/spacing+.75)
	var last=ceili(meter(1580,rate)/spacing+.75)
	for key in range(floori(float(first)/count),ceili(float(last)/count)+1):
		var anchor=(key*count-.75)*spacing
		if anchor>950:break
		if not cache.has(key):
			if cache.size()>=10:cache.erase(cache.keys()[0])
			cache[key]=_plots(v,far,rate,spacing,key*count,count)
		var data=cache[key]
		v._move_canvas(project(anchor,rate),y0)
		RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),data[0],data[1],data[2])
	v._reset()

func _plots(v,far,rate,spacing,begin,count):
	var grass=Color("#83b98a") if far else Color("#86ba57")
	var indices=PackedInt32Array()
	var pts=PackedVector2Array()
	var colors=PackedColorArray()
	var n=BANDS.size()
	for i in range(begin,begin+count):
		var m=(i-.75)*spacing
		if m>950:continue
		var w=spacing*rate*DENSITY
		var x=(i-begin)*w
		var color=PLOTS[int(v._rand(i+(48 if far else 27))*PLOTS.size())]
		var damp=smoothstep(710,980,m)
		var tone=color.lerp(grass,.41+.59*damp if far else .04+.96*damp)
		if far:tone=tone.lerp(Color("#bad8cd"),.32)
		var s1=sin(i*.67+rate)*.78
		var s2=sin(i*.67+.67+rate)*.78

		var first=pts.size()
		for j in n:
			var t=BANDS[j]
			var m1=m+t*spacing
			var y=_profile(m1,rate,29,208,158,.4) if far else _profile(m1,FARM,27,130,495,1.3)
			var light=0.0
			if j==0 or j==n-1:
				light=-.12 if far else -.16
			elif j%2==1:light=.08
			var c=tone.lightened(light) if light>=0 else tone.darkened(-light)
			var slant=lerpf(s1,s2,t)
			var layers=5 if far else 8
			for r in layers:
				var dy=PLOT_Y[r]
				var dx=slant*dy*.46+sin(.019*dy)*31
				var xx=x+t*w+dx
				var yy=y+2+dy
				pts.append(Vector2(xx,yy))
				var shaded=c.lerp(grass,clampf(dy/(95.0 if far else 271.0),0,1))
				colors.append(shaded)
				if r>0 and j>0:
					var k=first+j*layers+r
					indices.append_array(PackedInt32Array([k-layers-1,k-layers,k,k-layers-1,k,k-1]))
	return [indices,pts,colors]

func _orchards(v):
	if south or 268+lift*.176>=810:return
	for i in _cells(32,FARM,293):
		var m=i*32.0+2.5+14*v._rand(i+49)
		if m>1960:continue
		var forest=smoothstep(748,1034,m)-smoothstep(1410,1610,m)
		var x=project(m,FARM)
		var y=_farm_y(m)+17
		var size=.35+.26*v._rand(i+74)+.28*forest
		if forest>.42:
			v._blit("pines",x-145*size,y-230*size,326*size,245*size,Color("#c7dfdc"))
		else:
			v._blit("orchard",x-162*size,y-144*size,324*size,149*size)
			if i%2==0:v._blit("orchard",x+87*size,y-95*size,214*size,98*size,Color("#d9edc9"))
	# Widok drogi zaczyna się przy wrotach. Kierunek i szerokość każdego
	# zakrętu są stałe w przestrzeni, również podczas lotu wstecz.
	for m in [-137,12,175,339,504,740,1505,1632,1742,1905]:
		var x=project(m,FARM)
		if x< -273 or x>1583:continue
		var y=_farm_y(m)+38
		v._blit("cart_path",x-174,y-4,418,238)

func _shade(v,x,y,width):
	v._blit("contact_shadow",x-width*.44,y-width*.042,width,width*.087)


func prepare(v):
	# Elementy wielokrotnie wykorzystywane na stoku. Wektor jest
	# rasteryzowany tylko przy pierwszym załadowaniu widoku lotu.
	v._svg("contact_shadow",240,22,"""
	<path d="M1 13L27 7L51 7Q76 1 152 3L198 9L219 8L239 15L167 14L160 19L87 17L21 18L40 14Z" fill="#28563f" fill-opacity=".29" stroke="none"/>
	""",1.0)
	v._svg("cart_path",418,238,"""
	<path d="M212 0C232 22 367 19 356 44C342 76 129 55 130 82C130 101 283 91 284 129C284 176 135 151 107 238H4C87 130 205 156 219 130C228 116 84 108 95 78C108 45 317 53 329 42C339 31 224 26 205 0Z" fill="#efb95f" stroke="#d4a756" stroke-width="2"/>
	<path d="M212 1C232 22 367 19 356 44C342 76 129 55 130 82C130 101 283 91 284 129C284 176 135 151 107 238H45C100 136 261 153 261 128C261 102 104 111 108 79C112 49 344 59 346 42C347 25 218 26 210 1Z" fill="#ffe2a0" stroke="none"/>
	<path d="M322 34Q367 45 310 51M159 68C99 79 116 89 161 95M238 115Q289 135 191 152" stroke="#fff4b6" stroke-width="3"/>
	""",1.0)
	v._svg("orchard",324,149,"""
	<path d="M10 132Q8 102 31 96Q27 64 58 67Q75 53 90 81Q123 102 103 141L24 143Z" fill="#478869" stroke="#508e6e"/>
	<path d="M10 127Q9 103 32 97Q28 64 58 69Q75 53 88 82Q56 74 61 95Q37 90 39 109Q18 103 10 127Z" fill="#acc958" stroke="none"/>
	<path d="M84 125Q44 112 69 83Q55 37 110 43C118 -3 193 -5 200 44Q242 53 221 84Q229 110 182 127Z" fill="#65a059" stroke="#578159" stroke-width="3"/>
	<path d="M70 97Q56 78 79 78Q65 40 112 46Q132 -15 189 26Q146 14 149 42Q117 48 127 64Q99 59 107 81Q84 73 70 97Z" fill="#b0cd55" stroke="none"/>
	<path d="M74 107Q112 113 113 85Q150 92 152 56Q185 73 198 47Q240 52 218 87Q230 116 180 127L99 127Z" fill="#3c8160" stroke="none"/>
	<path d="M116 145L131 135L142 135L145 87L151 87L151 141L168 146Z" fill="#776946" stroke="#526941" stroke-width="3"/>
	<path d="M148 103L118 84M148 116L183 79" stroke="#466645" stroke-width="5"/>
	<path d="M176 136Q157 98 197 94Q197 69 227 75Q229 35 271 55Q312 57 294 96Q325 97 319 135Z" fill="#78af53" stroke="#568851" stroke-width="3"/>
	<path d="M172 117Q178 96 200 95Q200 70 228 78Q232 50 259 54Q239 60 246 81Q226 86 230 103Q193 96 194 117Z" fill="#c6d855" stroke="none"/>
	<path d="M186 134Q238 128 242 105Q273 114 291 94Q321 99 318 134Z" fill="#498457" stroke="none"/>
	<path d="M5 143L41 136L108 137L134 144ZM164 145L203 131L289 133L321 142Z" stroke="none" fill="#417855"/>
	<path d="M82 61L102 52M121 39Q139 14 156 16M208 93L221 88M44 84L52 79" stroke="#e4ea95" stroke-width="5"/>
	""",1.25)
	v._svg("silo",104,186,"""
	<path d="M16 45Q14 5 54 7C91 6 96 35 91 48L89 179Q51 186 14 179Z" fill="#e1ae76" stroke="#78514a" stroke-width="3"/>
	<path d="M18 45Q47 51 84 45L85 179L68 178L64 53L40 54L39 179L27 179Z" fill="#f3d9a1" stroke="none"/>
	<path d="M72 48H90V178L72 180V61Z" fill="#b27856" stroke="none"/>
	<path d="M7 43Q14 7 53 4Q91 5 98 43Q58 54 7 43Z" fill="#547587" stroke="#415865" stroke-width="4"/>
	<path d="M11 40Q30 3 61 10Q35 12 33 42Z" fill="#a4bdc4" stroke="none"/>
	<path d="M18 84Q54 93 86 84M18 136Q54 145 86 136" stroke="#846953" stroke-width="5"/>
	<path d="M55 25V181M74 31V180M55 48L74 51M55 69L74 69M55 86L74 86M55 106L74 106M55 124L74 124M55 146L74 145M55 165L74 164" stroke="#566571" stroke-width="3"/>
	<path d="M3 178H98V184H3Z" fill="#996541" stroke="none"/>
	""",1.25)
	v._svg("hamlet",332,138,"""
	<g stroke="#618886" stroke-width="2">
	<path d="M9 115Q9 80 37 90Q60 57 89 85Q113 69 115 108H193Q219 54 237 84Q267 69 265 93Q314 70 322 118Z" fill="#599379"/>
	<path d="M116 127V72L138 35L208 83V128Z" fill="#ffe5ae"/>
	<path d="M133 77L155 50L216 60L239 86Z" fill="#dd7241"/>
	<path d="M111 105V56H153V105Z" fill="#fee2b2"/>
	<path d="M106 58L131 5L158 58Z" fill="#48778b"/>
	<path d="M125 86V74Q131 60 138 74V86Z" fill="#659398"/>
	<path d="M27 130V98L61 89L96 99V129ZM196 130V101L239 79L287 102V131ZM90 131V102L134 86L164 104V132Z" fill="#f5d399"/>
	<path d="M17 104L34 82L78 80L99 103ZM84 107L119 85L145 85L169 107ZM186 103L207 83L272 83L297 102Z" fill="#bb6652"/>
	<path d="M42 116H50M69 116H78M110 119H120M139 119H149M208 117H217M229 117H238M261 117H271" stroke="#53768a" stroke-width="9"/>
	<path d="M4 135Q20 114 43 128Q72 109 88 126L141 132Q165 103 179 131L239 134Q286 104 320 133Z" fill="#709e72"/>
	</g>
	""",1.0)
	v._svg("sheep",130,98,"""
	<path d="M33 59L31 84H41L46 58M76 58L79 84L87 83L87 59" stroke="#554653" stroke-width="4" fill="#544e53"/>
	<path d="M16 49Q0 24 31 24Q37 2 58 16Q81 -1 90 20Q114 18 105 53Q111 71 87 70Q74 86 61 71Q38 81 31 65Q10 70 16 49Z" stroke="#615659" stroke-width="4" fill="#fff5c9"/>
	<path d="M17 49Q45 57 50 47Q73 59 89 43L97 65Q80 66 70 72Q43 69 31 62Q13 68 17 49Z" stroke="none" fill="#d0c595"/>
	<path d="M96 27Q111 22 118 45Q128 59 102 62Q85 63 89 39L75 41Q79 29 96 27Z" fill="#574651" stroke="#4a3c48" stroke-width="4"/>
	<circle cx="106" cy="40" r="4" fill="#fff4c9" stroke="none"/>
	""",1.15)
	v._svg("isle",432,88,"""
	<path d="M3 83L69 63L121 57L146 36L173 36L213 15L237 6L298 40L323 44L349 67L411 75L429 83Z" fill="#699faa" stroke="#7ea7b0" stroke-width="2"/>
	<path d="M56 77L135 58L187 64L262 47L311 59L392 82H27Z" fill="#538697" stroke="none"/>
	<path d="M135 49L170 29L190 30L241 9L285 33L261 34L234 25L187 45L165 44L131 59Z" fill="#8cb39f" stroke="none"/>
	<path d="M17 83L395 82L424 83M84 87H163M224 87H342" stroke="#bbe2df" stroke-width="2"/>
	""",1.0)
	v._svg("wavelet",427,29,"""
	<path d="M2 14L74 10L119 12Q151 10 174 7Q198 2 225 6L304 12L380 9L424 14L307 17L246 16L161 22L83 15Z" fill="#78e4d8" fill-opacity=".72" stroke="none"/>
	<path d="M26 14L92 12M125 14C175 14 178 1 217 6L242 10M272 13L330 14M364 12H391" stroke="#faffde" stroke-width="2.1"/>
	<path d="M83 18H142M179 25L237 22L269 24M302 18L352 19" stroke="#126d92" stroke-opacity=".63" stroke-width="3"/>
	""",1.1)
	v._svg("tussocks",339,63,"""
	<path d="M2 12Q85 13 146 5L200 11L276 6L337 14Q230 15 215 24L228 20L222 27L207 23L112 24L120 18Z" fill="#f3e970" fill-opacity=".28" stroke="none"/>
	<path d="M4 28L48 25L74 26M99 35L177 32M247 43L319 38" stroke="#fff9ba" stroke-width="3" stroke-opacity=".54"/>
	<path d="M95 53L85 42L99 49L104 37L108 50L120 47L113 54ZM217 19L209 9L219 14L224 6L226 15L238 14L226 21Z" stroke="none" fill="#4a8f48" fill-opacity=".67"/>
	<path d="M86 58H133M231 22L241 21" stroke="#407648" stroke-width="2"/>
	""",1.0)
	v._svg("pinecrest",381,66,"""
	<path d="M0 64L5 49L9 51L19 34L23 45L34 16L49 42L54 33L63 47L72 28L78 36L86 13L98 43L110 28L119 41L126 17L132 21L143 5L164 44L171 30L180 49L193 34L208 51L221 18L228 31L232 20L246 44L255 24L265 49L272 39L279 42L297 13L311 39L319 22L329 40L343 22L351 45L357 31L367 51L371 46L380 64Z" fill="#438976" stroke="none"/>
	<path d="M17 63L33 41L44 51L50 31L68 59L79 48L90 55L98 33L108 52L112 45L120 61L143 30L150 36L156 22L180 64L217 61L228 41L240 50L258 37L263 52L272 46L290 59L301 47L309 53L323 37L337 46L350 38L363 62Z" fill="#377569" stroke="none"/>
	""",1.0)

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
	v._svg("summit",540,211,"""
	<path d="M3 210L71 136L86 137L147 59L177 83L222 43L238 46L280 4L322 43L369 108L410 75L471 150L487 145L537 211Z" fill="#91b5bd" stroke="#7ea7b0"/>
	<path d="M147 59L119 150L161 135L174 141L280 4L238 125L265 112L243 165L369 108L410 75L391 144L351 162L325 197L157 210L45 208Z" fill="#76a3b2" stroke="none"/>
	<path d="M101 117L147 59L177 83L222 43L238 46L280 4L321 43L350 84L308 59L315 89L286 69L264 81L276 41L226 101L216 80L187 106L146 86L126 112L127 97Z" fill="#e1f1ea" stroke="none"/>
	<path d="M242 48L280 4L239 78L229 64L209 72L221 46ZM373 109L410 75L443 116L411 99L394 118L398 101Z" fill="#c2dedc" stroke="none"/>
	<path d="M1 210L95 167L146 173L194 139L261 178L321 146L357 170L451 158L538 210Z" fill="#a8c9c7" stroke="none"/>
	""",1.0)
	v._svg("pines",326,245,"""
	<g stroke="#3a6d5f" stroke-width="2.1">
	<path d="M61 243L62 189M260 244V167M154 245V150" stroke="#624e3a" stroke-width="12"/>
	<path d="M62 65L27 129L40 126L18 163L30 159L3 209L106 201L82 155L94 160L76 125L84 127Z" fill="#659d6e"/>
	<path d="M257 39L218 109L239 103L204 148L222 147L189 193L321 194L294 148L310 152L281 105L295 112Z" fill="#619565"/>
	<path d="M151 4L103 86L122 78L80 144L105 137L50 214L245 210L190 135L217 147L176 76L193 85Z" fill="#4a8d64"/>
	</g>
	<path d="M151 5L192 84L176 76L217 146L190 135L245 210L118 214L162 191L144 185L177 171L152 143L169 142L143 111L157 117L145 90L161 89L147 66Z" fill="#336c58" stroke="none"/>
	<path d="M111 83L150 12L132 60L144 56L115 104L131 98L104 136L123 130L90 176L125 153L105 196L57 210L107 135L84 141L124 77Z" fill="#83b269" stroke="none"/>
	<path d="M252 102L260 79L289 137M74 160L58 176L61 163L37 176M137 153L152 145L170 154" stroke="#337260" stroke-width="4"/>
	""",1.05)
	v._svg("hay",164,101,"""
	<g stroke="#a26938" stroke-width="2.4">
	<path d="M99 35Q137 30 145 38Q166 55 156 85L145 96H82Z" fill="#dd9c3d"/>
	<circle cx="95" cy="65" r="31" fill="#f3c459"/>
	<path d="M109 73Q101 88 86 79Q69 61 85 51Q105 41 110 61Q107 76 94 72Q88 69 91 61" stroke="#bb813d"/>
	<path d="M41 8Q79 0 101 10Q132 38 114 76L95 95H42Z" fill="#d89137"/>
	<path d="M73 9L90 17L76 16M86 35L114 42M85 70L101 71" stroke="#f8c35d" stroke-width="4"/>
	<ellipse cx="46" cy="51" rx="43" ry="44" fill="#ffda67"/>
	<path d="M50 86Q14 79 15 51Q19 15 52 16Q91 22 74 61Q60 82 35 70Q17 52 36 34Q53 23 62 45Q64 58 47 60L45 49"/>
	</g>
	<path d="M26 26L21 23M65 36L74 33M15 66L30 65M86 71L80 64" stroke="#fff1a7" stroke-width="4"/>
	""")
	v._svg("flowers",134,85,"""
	<g stroke="#588344" stroke-width="3">
	<path d="M29 80L24 40M75 81L65 23M97 80L117 47"/>
	<path d="M69 62Q45 57 42 39Q65 44 69 62Q75 43 90 43Q87 62 69 62ZM102 70Q100 56 85 55Q86 68 102 70Q113 57 129 63Q115 74 102 70ZM29 68L8 54Q8 68 29 68L46 58Q43 69 29 68Z" fill="#7ea647" stroke-width="1.5"/>
	</g>
	<g fill="#ffc638" stroke="#c58931"><circle cx="23" cy="37" r="16"/><circle cx="64" cy="22" r="20"/><circle cx="115" cy="39" r="13"/></g>
	<g fill="#995939" stroke="#ed953d" stroke-width="4"><circle cx="23" cy="37" r="10"/><circle cx="64" cy="22" r="13"/><circle cx="115" cy="39" r="8"/></g>
	""")
	v._svg("stones",216,97,"""
	<path d="M1 89L18 62L69 56L87 77L55 96Z M64 94L57 49L72 26L114 15L162 46L165 89Z M152 93L166 65L192 63L214 76L208 95Z" fill="#b79973" stroke="#806d60"/>
	<path d="M74 26L114 15L161 46L102 52L57 49ZM4 88L18 62L67 57L42 76ZM154 90L166 65L193 63L184 76Z" fill="#ead2a0" stroke="none"/>
	<path d="M104 52L160 46L164 89L127 92ZM53 93L69 61L76 89L65 94ZM188 96L192 83L214 76L208 95Z" fill="#937562" stroke="none"/>
	<path d="M39 59L24 32L43 44L51 14L57 42L69 33L60 57Z" fill="#7d9d5a" stroke="#5d7946"/>
	""")
	v._svg("trawler",258,156,"""
	<path d="M28 117L10 97L101 102L247 82L218 129L173 145L52 144Z" fill="#cb5540" stroke="#655451" stroke-width="3"/>
	<path d="M32 117L204 108L235 98L243 89L100 105L20 102Z" fill="#fcf5cb" stroke="none"/>
	<path d="M22 96H59V51L129 48L145 94L95 100Z" fill="#efe9c7" stroke="#4c6571" stroke-width="3"/>
	<path d="M68 63H86V79H68ZM95 63H111V78H95ZM119 62H126L132 77H119Z M45 42H132V53L45 56Z" fill="#3c7287" stroke="#395f71"/>
	<path d="M91 46L89 4L220 88M176 93L176 31L225 85M38 104V76L58 73" stroke="#42616d" stroke-width="3"/>
	<path d="M88 7L61 12L88 18Z" fill="#d74e38" stroke="#9e5536"/>
	<circle cx="60" cy="113" r="12" stroke="#fff7db" stroke-width="5"/><circle cx="158" cy="110" r="12" stroke="#fff7db" stroke-width="5"/>
	<path d="M2 142L42 140L202 145L253 139M42 152H179" stroke="#edf9ef" stroke-width="5"/>
	""")
	v._svg("arch",650,220,"""
	<path d="M5 195L54 175L93 96L142 85L160 69L204 68L254 32L352 38L386 14L438 27L463 111L494 119L507 156L556 172L624 182L644 200L330 198L307 123L272 104L221 104L187 143L181 196Z" fill="#eed5af" stroke="#84766f" stroke-width="2.7"/>
	<path d="M108 194L126 109L152 88L132 173L158 132L163 91L215 81L226 107L194 140L178 193ZM244 83L283 80L301 94L334 84L319 105L350 161L396 159L373 143L385 101L395 124L395 54L436 30L463 112L495 119L503 157L559 174L588 193L331 197L309 122L268 106L225 104Z" fill="#b29d87" stroke="none"/>
	<path d="M94 93L144 84L161 63L205 65L254 26L351 34L384 9L439 24L412 50L359 55L326 48L292 54L245 49L204 82L151 91L121 102L88 110Z" fill="#97ad70" stroke="#6b8757"/>
	<path d="M57 168L95 158L103 122M242 69L284 56L319 66M360 60L363 93L356 98L353 119M373 153L414 173L495 165" stroke="#fff1d2" stroke-width="6"/>
	<path d="M24 201L183 198M304 199L645 202M361 214L459 210M95 211L164 209" stroke="#e8faf0" stroke-width="4"/>
	""",1.0)
	v._svg("chalk",650,220,"""
	<path d="M5 203L46 176L119 166L125 129L186 99L199 61L257 44L277 24L403 8L462 39L471 98L512 108L532 145L581 148L605 172L643 204Z" fill="#f3d9ac" stroke="#ab9077" stroke-width="2.6"/>
	<path d="M61 203L128 175L161 170L177 122L190 133L194 101L236 57L253 59L234 84L226 136L192 156L217 179L237 141L298 135L312 158L286 203Z M309 132L359 27L404 19L425 66L396 55L401 110L458 113L453 171L385 194L364 118L342 91L336 132Z" fill="#c6a889" stroke="none"/>
	<path d="M376 17L459 42L471 99L511 109L537 158L493 159L511 173L605 179L638 202L403 202L423 144L392 121L404 94Z" fill="#a18b7c" stroke="none"/>
	<path d="M189 94L198 53L250 39L275 21L360 12L408 3L465 35L465 61L411 42L384 41L354 48L328 38L235 64Z" fill="#94ac64" stroke="#709058"/>
	<path d="M158 130L211 103L303 97L343 85M209 120L265 116M263 169L312 141L401 146M452 117L504 131M51 185L93 183L143 166" stroke="#fbe8c7" stroke-width="6"/>
	""",1.0)
	v._svg("mesa",520,220,"""
	<path d="M3 212L30 192L94 185L139 140L157 99L184 85L193 25L234 12L312 8L338 23L345 101L372 111L390 179L464 187L518 215Z" fill="#d88854" stroke="#b8774b" stroke-width="2.5"/>
	<path d="M14 210L127 188L161 120L211 98L209 34L258 31L246 119L274 137L218 143L150 207Z" fill="#f1b269" stroke="none"/>
	<path d="M310 10L338 25L346 103L373 113L396 180L462 187L515 214L327 210L322 150L293 119L312 104L318 48L276 43Z M264 93L269 42L287 48L272 117Z" fill="#b66848" stroke="none"/>
	<path d="M187 17L267 3L323 4L349 24L323 28L309 19L195 33L184 28Z" fill="#f1af64" stroke="#c58454"/>
	<path d="M208 68L258 64M142 155L198 152L265 148M303 96L336 100M101 188L235 180M344 121L362 132" stroke="#f0be80" stroke-width="6"/>
	""",1.0)
	v._svg("pyramid",422,238,"""
	<path d="M2 223L218 4L417 218L239 235Z" fill="#f2bc62" stroke="#b57f48" stroke-width="2.5"/>
	<path d="M218 4L417 218L240 235Z" fill="#bb7845" stroke="none"/>
	<path d="M182 40L218 4L260 48L218 39Z" fill="#ffe4a0" stroke="none"/>
	<path d="M172 61L205 62M150 81H185M103 130H130M126 154L196 155M40 204L128 206M118 187L150 188L151 205M167 113H227M101 166L140 167M250 104L279 103M263 143L345 142M294 181L330 177M304 180L305 193M255 207L357 204" stroke="#b68046" stroke-opacity=".62" stroke-width="3"/>
	<path d="M147 229V208L175 207L177 231Z" fill="#aa683f" stroke="#d39851"/>
	<path d="M3 226L35 208L116 215L209 219L269 208L326 212L384 207L420 220L269 235Z" fill="#fed784" stroke="none"/>
	""",1.0)
	v._svg("palace",404,217,"""
	<g stroke="#ac7d58" stroke-width="2">
	<path d="M5 212L8 138H53V72L46 65L80 66L75 76V137H112V98H286V143H331V67L323 60H360L353 66V161H396L401 212Z" fill="#ffe2a8"/>
	<path d="M113 98L115 206L151 211L149 98ZM257 98V203L296 211V98ZM55 76H65V137H55ZM336 69H344V143H335Z" fill="#d6986d" stroke="none"/>
	<path d="M131 98C104 58 154 57 193 17C224 53 273 44 257 98ZM45 64Q34 46 63 29Q91 47 82 64ZM323 59Q302 43 341 17Q374 42 362 59Z" fill="#509698" stroke="#366c77"/>
	<path d="M192 20Q155 54 164 93H132Q117 66 137 55Z M339 22Q328 40 333 55H323Q311 43 339 22Z" fill="#96cec0" stroke="none"/>
	<path d="M17 212V176Q30 155 43 176V212ZM155 211V148Q199 92 238 147V210ZM353 209V174Q365 149 382 174V211ZM107 204V162Q123 140 138 162V212ZM257 211V161Q271 137 285 161V211Z" fill="#a97154"/>
	<path d="M172 210V154Q198 121 223 154V210Z" fill="#5f6b6b"/>
	<path d="M103 98H295M6 140H105M296 144H354" stroke="#ed9d59" stroke-width="8"/>
	<path d="M193 25V5M63 40V18M341 22V4" stroke="#955e44" stroke-width="3"/>
	</g>
	""",1.15)
	v._svg("spring",1220,74,"""
	<path d="M3 39Q122 22 230 22T466 11Q654 3 768 16T1024 22Q1157 26 1216 46Q952 32 828 54T401 57Q248 51 3 39Z" fill="#58bfc2" stroke="#408e94" stroke-width="2"/>
	<path d="M55 39L498 24L969 27L1106 33M319 46L354 45M629 48L722 42M832 36L923 35M386 38L518 37" stroke="#bcf5dc" stroke-width="3"/>
	<path d="M299 31Q403 15 463 22Q366 25 299 31ZM875 39L786 46L715 46Z" fill="#48a5af" stroke="none"/>
	""",1.0)
	v._svg("station",350,189,"""
	<path d="M64 181L74 104H281L288 181M158 101L158 39L194 100L158 76L178 62" stroke="#68859b" stroke-width="6"/>
	<path d="M80 9Q73 73 153 53L80 9Z" fill="#d7eff3" stroke="#577e9c" stroke-width="3"/>
	<path d="M119 28L143 5M119 55L112 90M252 79V8L264 17" stroke="#6f8593" stroke-width="4"/>
	<path d="M254 11L301 19L254 37Z" fill="#f08a56" stroke="none"/>
	<path d="M48 154V88L69 63H244L307 89V153Z" fill="#d95946" stroke="#5d6879" stroke-width="3"/>
	<path d="M248 70L308 92V153H251ZM74 153V98H113V154Z" fill="#984e49" stroke="none"/>
	<path d="M40 90H248L308 92L250 61H67Z" fill="#ecf8ff" stroke="#5e889d"/>
	<path d="M134 106H158V129H134ZM167 106H190V129H167ZM198 106H222V129H198Z" fill="#fdf2a5" stroke="#e9b875"/>
	<path d="M4 175L134 168L236 166L345 178L94 186Z" fill="#6294b8" stroke="none" opacity=".5"/>
	""",1.0)
