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
# Kadr 16:9 dodaje po trzy odcinki siatki po bokach widoku 1280 × 800.
const SIDE_STEPS = 3
const VIEW_LEFT = -SIDE_STEPS*STEP
const VIEW_RIGHT = 1280.0-VIEW_LEFT
const SAMPLES = 57+2*SIDE_STEPS
# Kolejno od horyzontu po wierzch i spód ziemi.
const MEADOW = [Color("#9bcabd"),Color("#63a997"),Color("#7fcb4a"),Color("#b6de48"),Color("#66bc40"),Color("#98d747"),Color("#27825a")]
const WHEAT = [Color("#aac7ad"),Color("#98b786"),Color("#cdd980"),Color("#ffda5b"),Color("#fbb649"),Color("#abcf4e"),Color("#4f9450")]
const FOREST = [Color("#8fb5ae"),Color("#729e91"),Color("#619679"),Color("#68b864"),Color("#389c5e"),Color("#83c752"),Color("#257365")]
const COAST = [Color("#a3c5b8"),Color("#88b6a0"),Color("#a7cf86"),Color("#c7e478"),Color("#9ad267"),Color("#99d749"),Color("#709d57")]
const CHALK = [Color("#a1baae"),Color("#9ab59d"),Color("#e3ce9e"),Color("#acc875"),Color("#a4b570"),Color("#c5d578"),Color("#91795e")]
const SAND = [Color("#e2b87d"),Color("#d79164"),Color("#ffd270"),Color("#f29f46"),Color("#ffd971"),Color("#ffc454"),Color("#c56839")]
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

# Gdy kamera przesuwa się o ułamek odstępu próbek, zmieniamy macierz
# przesunięcia całego grzbietu. Relief i kolory pozostają w jego siatce.
class Ridge:
	var first=0
	var polar=-1.0
	var south=false
	var vertices=PackedVector2Array()
	var colors=PackedColorArray()
	var line=PackedVector2Array()
	var rim=PackedColorArray()
	func _init(n:int):
		vertices.resize(2*n)
		colors.resize(2*n)
		line.resize(n)
		rim.resize(n)

var ridges:Array[Ridge]=[]

func _init():
	for j in 5:ridges.append(Ridge.new(SAMPLES))
	points.resize(2*SAMPLES)
	fill.resize(2*SAMPLES)
	line.resize(SAMPLES)
	edge.resize(SAMPLES)
	for k in range(2,2*SAMPLES,2):
		faces.append_array(PackedInt32Array([k-2,k-1,k,k,k-1,k+1]))

func locate(v):
	position_m = DATA.track_m(v.f.x,v.dist_scale)
	offset = v.origin-CENTER
	# Zmieniamy parę brzegów w głębi pustyni, kiedy oba akweny są
	# daleko poza kadrem wszystkich warstw, również przy locie wstecz.
	south = v.f.act==2 and position_m>(DATA.SEA_END+DATA.SOUTH_SEA)*.5
	start = DATA.SOUTH_SEA if south else DATA.SEA_START
	end = DATA.ICE_SHORE if south else DATA.SEA_END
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
	return range(floori(meter(VIEW_LEFT-pad,rate)/spacing),ceili(meter(VIEW_RIGHT+pad,rate)/spacing)+1)

func _sea_at(m:float,width:float):
	var near=maxf(DATA.OASIS,start-width) if south else start-width
	return smoothstep(near,start+width,m)-smoothstep(end-width,end+width,m)

func _tone(m:float,j:int)->Color:
	if south and m>DATA.OASIS:
		if m<start:return GARDEN[j].lerp(SAND[j],smoothstep(DATA.OASIS+55,start-35,m))
		return SAND[j].lerp(FROST[j],smoothstep(start+50,end-120,m))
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
	if m>4200:
		var desert=smoothstep(4200,4690,m)-smoothstep(5710,6080,m)
		swell=lerpf(swell,1.42*sin(a*.89)+.42*sin(a*1.78),desert)
	return amp*swell*(1.0-deep)+drop*deep

func _ridge(v,j:int,rate:float,y:float,amp:float,width:float,drop:float,seed:float):
	if y-amp*1.9>806:return
	# Przesuwamy siatkę razem ze wzgórzem. Nawet przy dużej prędkości
	# załamania linii nie przeskakują pomiędzy próbkami ekranu.
	var span=STEP/(DENSITY*rate)
	var first=floori(meter(VIEW_LEFT,rate)/span)-1
	var band=ridges[j]
	if band.first!=first or band.polar!=v.polar or band.south!=south:
		band.first=first
		band.polar=v.polar
		band.south=south
		var gold=Color("#ffdd85").lerp(Color("#dcf5ff"),v.polar)
		var shade=Color("#315866").lerp(Color("#637bba"),v.polar)
		for i in SAMPLES:
			var m=(first+i)*span
			var crest=_profile(m,rate,amp,width,drop,seed)
			var phase=m*rate*.136
			var sun=.5+.3*cos(phase+seed)+.2*sin(phase*2.1)
			var col=_tone(m,j).lerp(gold,sun*.18)
			band.line[i]=Vector2(i*STEP,crest)
			band.rim[i]=col.lerp(gold,.49 if j<3 else .61)
			band.vertices[i*2]=band.line[i]
			band.vertices[i*2+1]=Vector2(i*STEP,crest+440)
			band.colors[i*2]=col
			band.colors[i*2+1]=col.lerp(shade,.52)
	v._move_canvas(project(first*span,rate),y)
	RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),faces,band.vertices,band.colors)
	v.draw_polyline_colors(band.line,band.rim,1.5 if j<3 else 3.0,true)
	v._reset()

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
	if not south or position_m<start+180:_dunes(v)
	_ridge(v,3,GROVE,569+lift*.337,20,72,318,4)
	if not south or position_m<start+140:_groves(v)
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
		v._blit("pines_far",x-130*s,y-245*s,326*s,245*s,tint)
		if forest or i%3!=0:v._blit("pines_far",x-367*s,y-201*s,270*s,201*s,tint)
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
		if horizon>1030:return
		for i in _cells(130,.137):
			var m=i*130.0
			if m<end-380 or m>end+280:continue
			var x=project(m,.137)
			var s=.52+.67*v._rand(i+278)
			v._blit("ice",x-160*s,horizon+6-174*s,320*s,200*s,Color("#cae6fb"))
		if position_m>start:return
	if horizon>1050:return
	for m in [3950,4046,4190,4334,4465]:
		var x=project(m,.151)
		if x<VIEW_LEFT-345 or x>VIEW_RIGHT+345:continue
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
	if south:return smoothstep(start-220,start,m)-smoothstep(end+60,end+370,m)
	return smoothstep(1430,1700,m)-smoothstep(4320,4620,m)

func _water(v):
	if horizon>=804:return
	# Zatoka zaczyna się i kończy za wzgórzami. Jej ostatni fragment
	# odjeżdża poza kadr razem z klifami, niezależnie od kierunku lotu.
	if south:
		if meter(VIEW_RIGHT,.123)<start-220 or meter(VIEW_LEFT,.123)>end+370:return
	elif meter(VIEW_RIGHT,.123)<1430 or meter(VIEW_LEFT,.123)>4620:return
	var blue=Color("#38d8d8").lerp(Color("#457896"),v.polar)
	var deep=Color("#0d5aa2").lerp(Color("#254869"),v.polar)
	for i in SAMPLES:
		var x=VIEW_LEFT+i*STEP
		var opacity=_bay(meter(x,.123))
		line[i]=Vector2(x,horizon)
		edge[i]=Color(blue.lightened(.42),opacity)
		points[i*2]=line[i]
		points[i*2+1]=Vector2(x,horizon+310)
		fill[i*2]=Color(blue,opacity)
		fill[i*2+1]=Color(deep,opacity)
	RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),faces,points,fill)
	v.draw_polyline_colors(line,edge,2.0,true)
	# Słoneczna ścieżka pozostaje pod słońcem. Jej przejrzystość
	# zmienia się wraz z przejściem do zatoki i na Ocean Południowy.
	var sun=1022-104*atan(v.travel/105000.0)
	var sheen=_bay(meter(sun,.123))*(.62-.48*v.polar)
	if sheen>.002:
		v._blit("glimmer",sun-210,horizon+3,420,245,Color(1,1,1,sheen))
		v._blit("glimmer",sun-255,horizon+6,500,304,Color(1,1,1,sheen*(.3+.14*sin(v.clock*1.6))))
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
			if a<.01 or x<VIEW_LEFT-246 or x>VIEW_RIGHT+246:continue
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
		if x<VIEW_LEFT-269 or x>VIEW_RIGHT+269:continue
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
		v._blit("ripples",x-93*s,y+2,186*s,111*s,Color(.43,.88,1,.48) if south else Color(1,1,1,.62))
		v._blit("wavelet",x-wake,y-3,2*wake,12,Color("#eaf5e9d1"))
		v._line(x-wake*.59,y+4,x+wake*.79,y+4,Color("#34688882"),9*s)
		if not south and i%3==0:
			v._blit("trawler",x-129*s,y-140*s,258*s,156*s)
		elif south and v._rand(i+76)<smoothstep(start+150,end-95,m):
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
		if x<VIEW_LEFT-270 or x>VIEW_RIGHT+270:continue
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
			v._blit("ripples",-172,2,344,134,Color(1,1,1,.62))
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
		v._blit("fir",x-50*size,z-149*size,100*size,153*size,Color("#c5e1ed"))
		var second=.30+.49*v._rand(i+6)+wood*.28
		v._blit("fir",x+51-50*second,z-149*second,100*second,153*second,Color("#b8d5ea"))
	for m in [-137,12,175,339,504,740]:
		var x=project(m,FARM)
		if x<=VIEW_LEFT-220 or x>=VIEW_RIGHT+230:continue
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
		if x<=VIEW_LEFT-164 or x>=VIEW_RIGHT+164:continue
		y=_farm_y(m)+34
		_shade(v,x,y,179)
		v._mill(x,y+3,.66 if m<430 else .89)
	for m in [1505,1632,1742,1905,1972]:
		var x=project(m,FARM)
		if x<VIEW_LEFT-208 or x>VIEW_RIGHT+170:continue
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
		if x<VIEW_LEFT-180 or x>VIEW_RIGHT+270:continue
		_shade(v,x,y-3,296)
		v._blit("mesa",x-154,y-128,309,131,Color("#f9dcc4"))
	for m in [5792,6035,6190 if south else 6314]:
		var x=project(m,FARM)
		y=_farm_y(m)+39
		if x<VIEW_LEFT-240 or x>VIEW_RIGHT+370:continue
		_shade(v,x,y-3,406)
		v._blit("palace",x-202,y-214,404,217)
	for i in _cells(31,FARM):
		var m=i*31.0
		if m<5720 or (south and m>start-80):continue
		var s=.44+.28*v._rand(i)
		v._blit("palm",project(m,FARM)-88*s,_farm_y(m)+43-231*s,176*s,250*s,Color("#c7dca8"))

func _groves(v):
	var y=598+lift*.337
	if y<878:
		for i in _cells(21,GROVE):
			var m=(i+.65*v._rand(i+208))*21
			if (m>2050 and m<3980) or (south and m>start-30):continue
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
	for i in _cells(19,GROVE,330):
		var m=i*19.0
		if m<830 or m>1640:continue
		var t=smoothstep(820,1040,m)-smoothstep(1420,1650,m)
		var x=project(m,GROVE)
		y=_grove_y(m)+44
		var s=.40+(.17+.52*t)*v._rand(i+12)
		_shade(v,x,y-4,328*s)
		var tint=Color("#bfdbe2").lerp(Color("#e4edcf"),v._rand(i+61))
		v._blit("pines",x-163*s,y-245*s,326*s,245*s,tint)
	for i in _cells(32,GROVE):
		var m=i*32.0
		if m<3960 or m>4570:continue
		var x=project(m,GROVE)
		y=_grove_y(m)+32
		var s=.39+.46*v._rand(i+33)
		_shade(v,x,y-2,209*s)
		v._blit("stones",x-108*s,y-97*s,216*s,97*s)
	var water_y=588+lift*.337
	for m in [5820,5960,6100,6240,6380]:
		if south and m>start-45:continue
		var x=project(m,GROVE)
		if x<VIEW_LEFT-624 or x>VIEW_RIGHT+624:continue
		v._blit("spring",x-610,water_y-17,1220,74)
		for j in 3:
			var size=.61+.24*v._rand(m+j)
			v._blit("palm",x-546+j*82,water_y+11-235*size,176*size,250*size)

func _outposts(v):
	var y=566+lift*.25
	if y>1020:return
	for i in _cells(249,.254,324):
		var m=i*249.0
		if m<end:continue
		var x=project(m,.254)
		_shade(v,x,y-3,350)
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
		if position_m>start+80:return
	for i in _cells(26,VERGE,345):
		var m=i*26+6*v._rand(i+209)
		if m>1820:continue
		ground=_edge_y(m)+48
		var x=project(m,VERGE)
		var size=.58+.44*v._rand(i+92)
		if m>875 and m<1530:
			_shade(v,x,ground-9,300*size)
			v._blit("pines",x-163*size,ground-9-245*size,326*size,245*size,Color("#eaf5ed"))
		else:
			_shade(v,x,ground-25,123*size)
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
		if m<4450 or (south and m>start-20):continue
		ground=_edge_y(m)+47
		var x=project(m,VERGE)-65*v._rand(i+24)
		var size=.43+v._rand(i+42)*.66
		var palm=m>5780
		var h=(250 if palm else 210)*size
		_shade(v,x+87*size,ground-12,156*size)
		v._blit("palm" if palm else "cactus",x,ground-12-h*.94,176*size,h)


# Stałe, nierówne odstępy. Jednakowe przęsła przy szybkim locie dawały
# efekt koła wozu, jakby płot zwalniał lub kręcił się wstecz.
func _post(v,i):
	return 4.3*i+1.65*(v._rand(i+815)-.5)

func _fence(v,_ground):
	# Krótkie odcinki pomiędzy miedzami. Płot podąża za zboczem
	# i nie kreśli przez całą planszę powtarzalnej, poziomej kreski.
	var motion=smoothstep(23,64,v.camera_speed)
	var wood=Color("#f2a04a")
	var stroke=Color("#5f3d37").lerp(wood,.63*motion)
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
				v._poly([0,-j,span,-j+slope,span,-j+6+slope,0,-j+6],tint,stroke,2.1)
				v._line(0,-j+1,span,-j+1+slope,Color("#ffe496a3"),1.8)
		v._poly([-4,0,-6,-cap+4,0,-cap,6,-cap+4,5,0],tint.darkened(.09),stroke,2.3)
		v._line(3,-cap+4,3,-2,Color("#ffe188"),2.1)
		v._reset()

func bounds(v,x_min:float=0.0,x_max:float=1280.0):
	var left=v._target_x(DATA.map_m(start,v.dist_scale))
	var right=v._target_x(DATA.map_m(end,v.dist_scale))
	return Vector2(clampf(left,x_min,x_max),clampf(right,x_min,x_max))

func _surface(v):
	var y=v.ground-10
	var wet=bounds(v,VIEW_LEFT,VIEW_RIGHT)
	var wave=Color("#2fcbd2").lerp(Color("#53889c"),v.polar)
	var deep=Color("#1f62a2").lerp(Color("#264368"),v.polar)
	if wet.x>VIEW_LEFT or wet.y<VIEW_RIGHT:
		# Każdy punkt podłoża zabiera ze sobą swój kolor, również po nawrocie.
		for i in SAMPLES:
			var x=VIEW_LEFT+i*STEP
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
	var start_m=position_m+(VIEW_LEFT-v.origin)/v.scale_x
	var last_m=position_m+(VIEW_RIGHT-v.origin)/v.scale_x
	for i in range(floori(start_m/3)-1,ceili(last_m/3)+1):
		var m=i*3.0
		var x=v._target_x(DATA.map_m(m,v.dist_scale))
		var width=3*v.scale_x
		var water=m+1.5>start and m+1.5<end
		var bank=absf(m-start)<4.0 or absf(m-end)<4.0
		var upper=_tone(m,5)
		var lower=_tone(m,6)
		var grass=m<1950 or (m>3970 and m<4370) or (m>5860 and (not south or m<start-110))
		v._move_canvas(x,y)
		if grass:
			# Źdźbła zmieniają położenie, wielkość i liczbę w kolejnych
			# fragmentach trasy. W pędzie zmniejsza się kontrast detalu.
			var seed=i*31
			var soft=smoothstep(21,69,v.camera_speed)
			var outline=Color("#387843").lerp(upper,soft*.77)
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
			v._poly(rim,v.CLEAR,outline,2.45)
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
	for m in [start,end]:
		var x=v._target_x(DATA.map_m(m,v.dist_scale))
		if x<VIEW_LEFT-220 or x>VIEW_RIGHT+220:continue
		if south and m==end:
			v._move_canvas(x,y)
			v._poly([0,0,131,-3,93,12,76,45,24,64,-6,57,-19,35,3,21],Color("#a6d9eb"))
			v._poly([-7,42,-10,86,-6,121,-13,183,16,183,26,44],Color("#a6d9eb"))
			v._poly([-8,3,3,-4,45,0,65,-8,130,0,40,9,-11,11],Color("#ecfafd"))
			v._poly([-7,0,-13,13,5,21,-19,38,-8,86,-14,142],v.CLEAR,v.WHITE,4)
			v._reset()
			continue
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
const PLOTS=[Color("#ffcd43"),Color("#bddd43"),Color("#f5a23c"),Color("#ffdf56"),Color("#86c63c"),Color("#5bbf47"),Color("#ffcc3e"),Color("#f29d3e")]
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
	if meter(VIEW_LEFT-430,rate)>980:return
	var cache=farmland[1 if far else 0]
	var count=5 if far else 3
	var first=floori(meter(VIEW_LEFT-300,rate)/spacing+.75)
	var last=ceili(meter(VIEW_RIGHT+300,rate)/spacing+.75)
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
	var grass=Color("#83b98a") if far else Color("#4cb552")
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
				light=-.14 if far else -.22
			elif j%2==1:light=.18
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
			v._blit("pines_far",x-145*size,y-230*size,326*size,245*size,Color("#c7dfdc"))
		else:
			v._blit("orchard",x-162*size,y-144*size,324*size,149*size)
			if i%2==0:v._blit("orchard",x+87*size,y-95*size,214*size,98*size,Color("#d9edc9"))
	# Widok drogi zaczyna się przy wrotach. Kierunek i szerokość każdego
	# zakrętu są stałe w przestrzeni, również podczas lotu wstecz.
	for m in [-137,12,175,339,504,740,1505,1632,1742,1905]:
		var x=project(m,FARM)
		if x<VIEW_LEFT-273 or x>VIEW_RIGHT+303:continue
		var y=_farm_y(m)+38
		v._blit("cart_path",x-174,y-4,418,238)

func _shade(v,x,y,width):
	v._blit("contact_shadow",x-width*.89,y-width*.044,width*1.34,width*.133)


# Elementy dużych sylwetek zachowują punkty mocowania poprzednich modeli.
# Ciepłe światło z prawej i chłodny cień od strony lewego stoku.
func _landmarks(v):
	v._svg("poplar",110,220,"""
	<path d="M37 213L49 205L51 149H61L65 207L77 214Z" fill="#9e5537" stroke="#573345" stroke-width="5"/>
	<path d="M57 183L58 204L69 212L62 201L61 178Z" fill="#ffb562" stroke="none"/>
	<path d="M54 182C41 186 14 178 17 158Q3 148 11 128C1 113 8 87 18 82Q10 51 35 38C32 19 42 3 55 5Q79 6 79 39Q101 51 90 83Q109 92 100 118C111 143 96 159 88 159Q81 181 54 182Z" fill="#62bf3a" stroke="#245042" stroke-width="5"/>
	<g stroke="none">
	<path d="M40 23Q35 41 50 52C27 51 16 79 36 96Q14 109 40 127C54 139 68 120 67 114Q86 122 99 104Q99 121 89 128C97 142 91 151 80 153Q73 174 49 164Q34 174 22 157C11 158 8 141 17 128Q0 96 21 84Q14 52 38 40Z" fill="#3c9f49"/>
	<path d="M17 128Q20 145 38 139C42 165 73 154 78 146Q91 148 100 133Q99 150 86 157Q80 183 54 179C32 181 23 173 20 156Q6 146 17 128Z" fill="#278457"/>
	<path d="M40 42Q37 11 56 8Q78 10 76 41Q95 53 89 72L84 82Q100 88 100 102C93 89 80 92 73 102C65 105 57 98 57 88Q77 73 66 64Q78 45 63 39Q57 31 40 42Z" fill="#c1e738"/>
	<path d="M55 15Q69 12 70 30Q64 23 57 24Z" fill="#fff881"/>
	<ellipse cx="70" cy="50" rx="5" ry="7" fill="#fff881"/>
	</g>
	<path d="M55 181L54 100M54 139L32 120M55 150L79 129M54 119L68 105" stroke="#265b43" stroke-width="5"/>
	<path d="M31 74Q30 65 39 61M80 64L81 69M77 106L81 102" stroke="#95e14b" stroke-width="6"/>
	<path d="M16 215L29 207L37 211L35 205L46 212L60 214L79 208L75 214L96 213L88 217L27 217Z" fill="#34794a" stroke="none"/>
	""")
	v._svg("barn",213,154,"""
	<path d="M12 142V89L45 40L150 31L197 82L196 144L115 149Z" fill="#d33433" stroke="#512c39" stroke-width="4.2"/>
	<path d="M14 87L106 79L113 146L13 140Z" fill="#aa2c3c" stroke="none"/>
	<path d="M26 96V135M39 98V137M55 97V136M71 97V136M86 96V136M99 93V136" stroke="#c34e3b" stroke-width="3"/>
	<path d="M11 92L107 82L104 100L12 107Z" fill="#572e37" opacity=".65" stroke="none"/>
	<path d="M4 98L27 51L59 29L155 17L115 90Z" fill="#404976" stroke="#342f48" stroke-width="4.2"/>
	<path d="M7 95L29 52L114 42L103 84Z" fill="#333f64" stroke="none"/>
	<path d="M18 77L105 67M51 58L43 76M88 51L84 68M52 39L132 29M97 34L88 43M67 28L59 38" stroke="#62778a" stroke-width="2.5"/>
	<path d="M27 52L124 41M58 29L153 18" stroke="#a9b5b4" stroke-width="3"/>
	<path d="M66 31L65 15L86 13L88 28Z" fill="#efb964" stroke="#67483f" stroke-width="2.5"/>
	<path d="M63 16L74 4L91 14ZM70 20H80V27H70Z" fill="#4d4651" stroke="#63433a"/>
	<path d="M23 110L40 109V126L23 125ZM50 109L67 108V125L50 125ZM79 107L94 106V124L79 124Z" fill="#403546" stroke="#ffdea8" stroke-width="3"/>
	<path d="M24 111L37 110L25 121ZM52 110L64 109L52 120ZM80 108L92 107L80 118Z" fill="#92d7d2" stroke="none"/>
	<path d="M12 140L110 145M14 99L14 140M110 87L109 145" stroke="#de9a6f" stroke-width="5"/>
	<path d="M110 145V86L122 49L154 19L185 40L198 85V143Z" fill="#ff5331" stroke="#6b3037" stroke-width="4.2"/>
	<path d="M118 87L123 54L154 25L183 44L193 82L194 139L184 140L179 58L154 36L132 55L126 120L116 132Z" fill="#ff994c" stroke="none"/>
	<path d="M115 96L115 82L151 38L185 75L182 63L154 27L121 52Z" fill="#b33b31" stroke="none"/>
	<path d="M105 92L119 46L153 14L190 41L206 85L198 88L182 48L154 26L126 54L114 93Z" fill="#ffe7ad" stroke="#5a3541" stroke-width="4.2"/>
	<path d="M154 16L189 42L205 84" stroke="#fffacc" stroke-width="3"/>
	<path d="M116 88L193 85M113 144L196 141M194 87L195 142" stroke="#ffe2a3" stroke-width="5"/>
	<path d="M144 70V51H163V70ZM129 145V97L178 96V144Z" fill="#713137" stroke="#fff1c8" stroke-width="5"/>
	<path d="M135 141V103L172 102V140Z" fill="#a03932" stroke="none"/>
	<path d="M132 143L176 98M131 100L175 142M153 99V142" stroke="#ffe7b0" stroke-width="4"/>
	<path d="M146 67L148 61L153 64L161 60V68Z" fill="#ffc352" stroke="none"/>
	<path d="M4 147L17 141L27 144L31 139L44 146L61 144L102 149L121 146L123 151L53 150Z" fill="#666f3b" stroke="none"/>
	""")
	v._svg("mill",139,205,"""
	<path d="M12 193L34 43L97 42L121 193Q73 203 12 193Z" fill="#fff1c9" stroke="#563940" stroke-width="4.6"/>
	<path d="M35 44L68 45L48 106L45 147L50 196L14 192Z" fill="#e4b580" stroke="none"/>
	<path d="M34 52L100 50L104 66L30 71ZM22 134L111 128L115 161L19 170Z" fill="#956660" opacity=".52" stroke="none"/>
	<path d="M76 11L75 4L96 8L81 12L77 10V25" fill="#d83f32" stroke="#a8392b"/>
	<path d="M21 53Q22 28 56 13L66 6L80 13Q102 21 112 50Z" fill="#c52e31" stroke="#612f3b" stroke-width="4.6"/>
	<path d="M52 47L66 9Q93 18 107 45L82 43L85 49Z" fill="#ff5729" stroke="none"/>
	<path d="M68 13Q93 20 105 44M100 58L107 107M112 149L118 189" stroke="#ffcd82" stroke-width="4"/>
	<path d="M27 40L57 38M27 53L110 50" stroke="#714042" stroke-width="4"/>
	<path d="M54 112V88Q65 76 77 88V112ZM96 107V92L100 91L103 105Z" fill="#507284" stroke="#945238" stroke-width="3"/>
	<path d="M65 85V112M53 98H78M50 113H82" stroke="#fff1cd" stroke-width="3"/>
	<path d="M37 80L43 79M83 69H90M79 118H87M86 114H92M95 171H104M26 178H35M34 174H41M28 105H32" stroke="#af7453" stroke-width="3.5"/>
	<path d="M11 118L11 137L122 132L121 113M26 137V119M43 137V118M63 136V117M84 135V116M102 134V115M7 117L124 112M22 138L29 157M110 132L106 152" stroke="#7b4b37" stroke-width="3.6"/>
	<path d="M6 132Q65 139 126 128V138Q71 147 6 141Z" fill="#996342" stroke="#52313c" stroke-width="4.6"/>
	<path d="M8 133Q69 139 125 129" stroke="#e8aa66" stroke-width="3"/>
	<path d="M48 197V165Q64 143 82 164V197Z" fill="#84452c" stroke="#5d2f3c" stroke-width="4.6"/>
	<path d="M58 163V195M72 164V195M75 186H80M15 189L43 190" stroke="#c4864c" stroke-width="3"/>
	<path d="M4 197L23 190L34 195L37 189L50 200L16 201ZM86 199L99 194L103 186L108 192L117 189L130 198Z" fill="#8ca345" stroke="none"/>
	""")
	v._svg("sail",46,177,"""
	<path d="M24 174L23 9" stroke="#653e2b" stroke-width="7"/>
	<path d="M23 139L24 5L3 6L4 44L7 71L3 108L6 131Z" fill="#fff8d8" stroke="#573145" stroke-width="3.65"/>
	<path d="M5 10L21 6L22 133L13 128L14 74Z" fill="#ffe9af" stroke="none"/>
	<path d="M4 18L22 16M5 116L22 119" stroke="#f5432a" stroke-width="10"/>
	<path d="M27 131L43 117V3L26 7Z" fill="#e7c696" stroke="#573145" stroke-width="3.65"/>
	<path d="M27 28L42 23M27 50L42 45M27 73L42 68M27 95L42 90M27 118L42 113" stroke="#93573d" stroke-width="4"/>
	<path d="M25 168L24 12" stroke="#ffc470" stroke-width="2"/>
	""")
	v._svg("lighthouse",116,202,"""
	<path d="M25 193L37 53H76L91 193Z" fill="#fffae7" stroke="#263a58" stroke-width="4.9"/>
	<path d="M35 81Q59 88 78 79L81 117Q59 125 32 118ZM29 152Q59 160 84 150L89 192L26 194Z" stroke="none" fill="#ff4131"/>
	<path d="M38 52L57 53L52 193L26 192Z" fill="#3c5071" opacity=".39" stroke="none"/>
	<path d="M72 54L85 187" stroke="#ffd99b" stroke-width="4"/>
	<path d="M34 59L77 57L78 63L35 73Z" fill="#49566a" stroke="none"/>
	<path d="M28 48H85V59H28ZM38 22H76V49H38Z" fill="#334760" stroke="#263a58" stroke-width="4.9"/>
	<path d="M34 24L57 6L81 24Z" fill="#dc4332" stroke="#453049" stroke-width="4.9"/>
	<path d="M59 8L78 23L67 21Z" fill="#ff9f4d" stroke="none"/>
	<path d="M44 29H71V44H44Z" fill="#fff391" stroke="#e99646"/>
	<path d="M28 49V37H37M76 37H86V48M23 51H91M52 27V45M63 27V45" stroke="#303e4d" stroke-width="3"/>
	<path d="M59 74V80M59 97V104M59 130V140M58 167V190" stroke="#354254" stroke-width="9"/>
	<path d="M3 196L13 176L29 168L47 179L57 195M58 195L79 181L95 184L106 196" fill="#596979" stroke="#465b6b"/>
	<path d="M14 178L29 169L47 180L32 181L31 190L24 177ZM73 185L93 183L102 193L89 188Z" fill="#b9b3a5" stroke="none"/>
	""")
	v._svg("yacht",162,177,"""
	<path d="M81 160L82 14" stroke="#4a2d48" stroke-width="4.8"/>
	<path d="M79 33Q31 74 14 134L76 127Z" fill="#ffdf94" stroke="#523949" stroke-width="4.8"/>
	<path d="M79 33Q40 77 30 128L45 120Z" fill="#fffbdf" stroke="none"/>
	<path d="M86 17Q129 63 148 132L87 134Z" fill="#fffce9" stroke="#523949" stroke-width="4.8"/>
	<path d="M87 31Q110 72 102 132H88Z" fill="#eadac2" stroke="none"/>
	<path d="M86 60L109 50L128 83L87 106ZM82 13L46 8L57 19L44 25L82 29Z" fill="#ff3d26" stroke="none"/>
	<path d="M16 130L77 126M84 135L149 131" stroke="#885b3c" stroke-width="4"/>
	<path d="M6 140Q82 148 155 132L134 161L116 165H32Z" fill="#984233" stroke="#4a2d48" stroke-width="4.8"/>
	<path d="M17 146Q79 154 144 142L139 151L24 154Z" fill="#ffce6b" stroke="none"/>
	<path d="M4 168L55 162L75 165L132 162L160 165L123 173H30Z" stroke="none" fill="#bcfff3"/>
	""")
	v._svg("ripples",344,132,"""
	<path d="M13 1L322 1L249 8L305 13L202 15L273 22L182 25L219 31L97 29L126 24L31 17L103 15L23 10L63 8Z" stroke="none" fill="#1c5269" opacity=".64"/>
	<path d="M114 31H227L192 37L246 40L150 45L107 41L152 37ZM136 51H232L171 55L210 62L134 64L166 59Z" fill="#1b6b86" stroke="none" opacity=".63"/>
	<path d="M131 29L205 29L186 36L214 38L162 41L152 45L129 43L166 39Z M161 66L196 67L167 71L199 77L136 76L152 71Z" fill="#b45445" stroke="none" opacity=".80"/>
	<path d="M154 45L199 45L182 48L214 51L149 55L169 50ZM159 78H200L175 82L186 87L143 87L174 82Z" fill="#e2ece4" stroke="none" opacity=".78"/>
	<path d="M7 6H68M75 26H156M193 17H321M239 34H288M160 63H203M151 94H176M189 115H197" stroke="#c1fcf5" stroke-width="2.4"/>
	""",1.0)
	v._svg("glimmer",410,240,"""
	<g stroke="none">
	<path d="M164 1H248L374 232L31 239Z" fill="#fffac4" opacity=".06"/>
	<path d="M133 1L262 1L237 7L276 12L189 16L72 12L151 8ZM95 22L304 20L277 26L220 24L136 29ZM141 36L245 32L255 37L302 39L195 43L167 40L87 43Z" fill="#fffad0" opacity=".76"/>
	<path d="M21 59L132 56L179 58L310 54L267 61L171 64L158 61L70 63ZM123 76L269 72L271 76L352 78L133 82ZM63 98L109 97L141 102L92 103ZM215 98L369 90L275 99L238 103ZM92 118L248 113L267 119L177 122Z" fill="#fff4b1" opacity=".6"/>
	<path d="M18 146L157 142L113 150L99 148ZM199 164L326 158L360 162L245 167ZM5 199L118 192L204 196L113 202ZM227 224L407 218L272 227Z" fill="#fff8d5" opacity=".47"/>
	</g>
	<path d="M74 29H123M209 33H249M314 49H364M53 74H92M121 93H166M202 123H271M281 195H354M59 216H116" stroke="#fff9cd" stroke-width="3"/>
	""",1.0)

func prepare(v):
	_landmarks(v)
	# Elementy wielokrotnie wykorzystywane na stoku. Wektor jest
	# rasteryzowany tylko przy pierwszym załadowaniu widoku lotu.
	v._svg("contact_shadow",240,22,"""
	<path d="M1 13L27 7L51 7Q76 1 152 3L198 9L219 8L239 15L167 14L160 19L87 17L21 18L40 14Z" fill="#124f53" fill-opacity=".31" stroke="none"/>
	""",1.0)
	v._svg("cart_path",418,238,"""
	<path d="M212 0C232 22 367 19 356 44C342 76 129 55 130 82C130 101 283 91 284 129C284 176 135 151 107 238H4C87 130 205 156 219 130C228 116 84 108 95 78C108 45 317 53 329 42C339 31 224 26 205 0Z" fill="#efb95f" stroke="#ad7437" stroke-width="2.65"/>
	<path d="M212 1C232 22 367 19 356 44C342 76 129 55 130 82C130 101 283 91 284 129C284 176 135 151 107 238H45C100 136 261 153 261 128C261 102 104 111 108 79C112 49 344 59 346 42C347 25 218 26 210 1Z" fill="#ffe2a0" stroke="none"/>
	<path d="M322 34Q367 45 310 51M159 68C99 79 116 89 161 95M238 115Q289 135 191 152" stroke="#fff4b6" stroke-width="3"/>
	""",1.0)
	v._svg("orchard",324,149,"""
	<g transform="translate(324 0) scale(-1 1)">
	<path d="M10 132Q8 102 31 96Q27 64 58 67Q75 53 90 81Q123 102 103 141L24 143Z" fill="#3c9657" stroke="#2e624c" stroke-width="5.3"/>
	<path d="M10 127Q9 103 32 97Q28 64 58 69Q75 53 88 82Q56 74 61 95Q37 90 39 109Q18 103 10 127Z" fill="#b4e140" stroke="none"/>
	<path d="M84 125Q44 112 69 83Q55 37 110 43C118 -3 193 -5 200 44Q242 53 221 84Q229 110 182 127Z" fill="#60bd41" stroke="#325d48" stroke-width="5.3"/>
	<path d="M70 97Q56 78 79 78Q65 40 112 46Q132 -15 189 26Q146 14 149 42Q117 48 127 64Q99 59 107 81Q84 73 70 97Z" fill="#b1e645" stroke="none"/>
	<path d="M74 107Q112 113 113 85Q150 92 152 56Q185 73 198 47Q240 52 218 87Q230 116 180 127L99 127Z" fill="#31945e" stroke="none"/>
	<path d="M116 145L131 135L142 135L145 87L151 87L151 141L168 146Z" fill="#776946" stroke="#526941" stroke-width="3"/>
	<path d="M148 103L118 84M148 116L183 79" stroke="#466645" stroke-width="5"/>
	<path d="M176 136Q157 98 197 94Q197 69 227 75Q229 35 271 55Q312 57 294 96Q325 97 319 135Z" fill="#70c83f" stroke="#326244" stroke-width="5.3"/>
	<path d="M172 117Q178 96 200 95Q200 70 228 78Q232 50 259 54Q239 60 246 81Q226 86 230 103Q193 96 194 117Z" fill="#d4f055" stroke="none"/>
	<path d="M186 134Q238 128 242 105Q273 114 291 94Q321 99 318 134Z" fill="#378d51" stroke="none"/>
	<path d="M5 143L41 136L108 137L134 144ZM164 145L203 131L289 133L321 142Z" stroke="none" fill="#417855"/>
	<path d="M82 61L102 52M121 39Q139 14 156 16M208 93L221 88M44 84L52 79" stroke="#f2fa81" stroke-width="5"/>
	</g>
	""",1.25)
	v._svg("silo",104,186,"""
	<path d="M16 45Q14 5 54 7C91 6 96 35 91 48L89 179Q51 186 14 179Z" fill="#e1ae76" stroke="#583743" stroke-width="4.2"/>
	<path d="M39 48Q62 51 89 45L89 179L70 178L68 53L57 54L56 179L39 179Z" fill="#f3d9a1" stroke="none"/>
	<path d="M16 45L38 49L38 178L16 178Z" fill="#b27856" stroke="none"/>
	<path d="M7 43Q14 7 53 4Q91 5 98 43Q58 54 7 43Z" fill="#547587" stroke="#34405a" stroke-width="4.2"/>
	<path d="M49 6Q87 8 95 39L73 42Q70 14 49 6Z" fill="#a4bdc4" stroke="none"/>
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
	<path d="M33 59L31 84H41L46 58M76 58L79 84L87 83L87 59" stroke="#342e43" stroke-width="5" fill="#554460"/>
	<path d="M16 49C3 38 14 22 28 24Q35 4 54 15Q79 -2 89 20Q114 18 105 53Q111 71 87 70Q74 86 61 71Q38 81 31 65Q10 70 16 49Z" stroke="#503c48" stroke-width="5.6" fill="#fff9dc"/>
	<path d="M19 48Q40 56 48 45Q60 57 78 47L91 66Q85 63 80 69Q67 76 62 66Q41 81 32 61Q17 66 19 48Z" stroke="none" fill="#d7bb93"/>
	<path d="M92 25Q112 20 120 44Q127 63 103 63Q81 66 85 43Q66 39 75 29Q81 26 92 25Z" fill="#58425b" stroke="#382d43" stroke-width="5"/>
	<path d="M53 28Q66 13 77 25M27 37Q29 32 36 32" stroke="#ffffff" stroke-width="8"/>
	<ellipse cx="105" cy="38" rx="8" ry="9" fill="#fff7df" stroke="none"/>
	<circle cx="108" cy="39" r="4.3" fill="#2c253d" stroke="none"/>
	<path d="M103 56Q110 58 115 52" stroke="#fbb6a5" stroke-width="3"/>
	""",1.15)
	v._svg("isle",432,88,"""
	<path d="M3 83L69 63L121 57L146 36L173 36L213 15L237 6L298 40L323 44L349 67L411 75L429 83Z" fill="#699faa" stroke="#7ea7b0" stroke-width="2"/>
	<path d="M56 77L135 58L187 64L262 47L311 59L392 82H27Z" fill="#538697" stroke="none"/>
	<path d="M135 49L170 29L190 30L241 9L285 33L261 34L234 25L187 45L165 44L131 59Z" fill="#8cb39f" stroke="none"/>
	<path d="M17 83L395 82L424 83M84 87H163M224 87H342" stroke="#bbe2df" stroke-width="2"/>
	""",1.0)
	v._svg("wavelet",427,29,"""
	<path d="M2 14L74 10L119 12Q151 10 174 7Q198 2 225 6L304 12L380 9L424 14L307 17L246 16L161 22L83 15Z" fill="#83f9e6" fill-opacity=".72" stroke="none"/>
	<path d="M26 14L92 12M125 14C175 14 178 1 217 6L242 10M272 13L330 14M364 12H391" stroke="#faffde" stroke-width="2.1"/>
	<path d="M83 18H142M179 25L237 22L269 24M302 18L352 19" stroke="#1274a1" stroke-opacity=".63" stroke-width="3"/>
	""",1.1)
	v._svg("tussocks",339,63,"""
	<path d="M2 12Q85 13 146 5L200 11L276 6L337 14Q230 15 215 24L228 20L222 27L207 23L112 24L120 18Z" fill="#eff465" fill-opacity=".34" stroke="none"/>
	<path d="M4 28L48 25L74 26M99 35L177 32M247 43L319 38" stroke="#fff9ba" stroke-width="3" stroke-opacity=".54"/>
	<path d="M95 53L85 42L99 49L104 37L108 50L120 47L113 54ZM217 19L209 9L219 14L224 6L226 15L238 14L226 21Z" stroke="none" fill="#338445" fill-opacity=".8"/>
	<path d="M86 58H133M231 22L241 21" stroke="#407648" stroke-width="2"/>
	""",1.0)
	v._svg("pinecrest",381,66,"""
	<path d="M0 64L5 49L9 51L19 34L23 45L34 16L49 42L54 33L63 47L72 28L78 36L86 13L98 43L110 28L119 41L126 17L132 21L143 5L164 44L171 30L180 49L193 34L208 51L221 18L228 31L232 20L246 44L255 24L265 49L272 39L279 42L297 13L311 39L319 22L329 40L343 22L351 45L357 31L367 51L371 46L380 64Z" fill="#438976" stroke="none"/>
	<path d="M17 63L33 41L44 51L50 31L68 59L79 48L90 55L98 33L108 52L112 45L120 61L143 30L150 36L156 22L180 64L217 61L228 41L240 50L258 37L263 52L272 46L290 59L301 47L309 53L323 37L337 46L350 38L363 62Z" fill="#377569" stroke="none"/>
	""",1.0)

	v._svg("cottage",151,110,"""
	<path d="M9 49L45 16L98 31L141 43V100H9Z" fill="#eed8ac" stroke="#414050" stroke-width="4.05"/>
	<path d="M85 50L113 18L141 44V101H85Z" fill="#fff3cd" stroke="#414050" stroke-width="4.05"/>
	<path d="M23 27V7H35V32Z" fill="#c96546"/><path d="M20 6H38V12H20Z" fill="#cc8564"/>
	<path d="M2 50L32 16H114L84 51Z" fill="#308ea1" stroke="#37445a" stroke-width="4.05"/>
	<path d="M5 45L33 13H114L146 48" stroke="#ee6634" stroke-width="8"/>
	<path d="M14 37L89 38M24 25H100" stroke="#d2e0cd" stroke-width="2"/>
	<path d="M96 99V66H109V99ZM120 60H133V77H120ZM19 63H33V80H19ZM50 63H65V80H50Z" fill="#467584" stroke="#a67851" stroke-width="3"/>
	<path d="M6 97H86V103H6ZM84 97H144V103H84Z" fill="#97694c"/>
	<circle cx="113" cy="45" r="7" stroke="#414050" stroke-width="4.05" fill="#80b4c6"/>
	""")
	v._svg("summit",540,211,"""
	<path d="M3 210L71 136L86 137L147 59L177 83L222 43L238 46L280 4L322 43L369 108L410 75L471 150L487 145L537 211Z" fill="#91b5bd" stroke="#7ea7b0"/>
	<path d="M147 59L119 150L161 135L174 141L280 4L238 125L265 112L243 165L369 108L410 75L391 144L351 162L325 197L157 210L45 208Z" fill="#76a3b2" stroke="none"/>
	<path d="M101 117L147 59L177 83L222 43L238 46L280 4L321 43L350 84L308 59L315 89L286 69L264 81L276 41L226 101L216 80L187 106L146 86L126 112L127 97Z" fill="#e1f1ea" stroke="none"/>
	<path d="M242 48L280 4L239 78L229 64L209 72L221 46ZM373 109L410 75L443 116L411 99L394 118L398 101Z" fill="#c2dedc" stroke="none"/>
	<path d="M1 210L95 167L146 173L194 139L261 178L321 146L357 170L451 158L538 210Z" fill="#a8c9c7" stroke="none"/>
	""",1.0)
	# Te same świerki z różnych planów. Obrys najjaśniejszych gałęzi
	# łapie słońce od prawej. Trzy drzewa z przodu są jedną teksturą.
	var fir="""
	<path d="M29 149L44 144V92H57L56 143L69 148L48 150Z" fill="#613e34" stroke="#394a3e" stroke-width="3.5"/>
	<path d="M52 124L54 124V146L57 148L51 146Z" fill="#ecaa63" stroke="none"/>
	<path d="M50 4Q45 21 23 45L33 44Q28 61 13 75L24 74Q17 92 6 100L20 100Q14 118 3 126L24 125L21 130L42 128L48 135L57 129L78 132L75 124L97 127Q80 110 79 100L94 101Q75 79 74 71L86 74Q72 57 68 44L79 47Q55 18 50 4Z" fill="#288e61" stroke="#204c48" stroke-width="4"/>
	<g stroke="none">
	<path d="M48 18Q38 40 39 50L43 49L29 70L39 66L20 96L34 92L16 123L25 121L40 109L45 114L60 106L75 126L55 125L48 131L42 125L25 127L28 122L8 123Q20 106 23 97L12 97L28 71L18 72Q34 54 36 41L30 42Z" fill="#16715e"/>
	<path d="M51 12L74 43L63 40L80 70L69 65L86 96L73 93L91 123L70 115L59 96L68 99L55 72L65 78L52 47L60 50Z" fill="#6fc347"/>
	<path d="M51 14L62 30L55 27L57 42ZM64 52L71 64L62 59ZM70 76L79 90L68 85ZM76 103L86 118L74 114Z" fill="#b7ed57"/>
	</g>
	<path d="M32 44L42 39L48 44L58 41M24 74L40 68L46 74L58 69M20 100L34 93L43 98L54 93L64 97" stroke="#22614e" stroke-width="3"/>
	"""
	# Rozproszone światło redukuje kontrast lasu w głębi doliny.
	v._svg("fir",100,153,_mist(fir))
	var cluster='<g transform="translate(2 71) scale(1.13)">'+fir+'</g>'
	cluster+='<g transform="translate(194 37) scale(1.29 1.36)">'+fir+'</g>'
	cluster+='<g transform="translate(71 1) scale(1.64 1.58)">'+fir+'</g>'
	cluster+="""
	<path d="M17 244L23 237L35 240L37 230L49 238Q57 223 73 233L79 229Q96 233 112 243ZM171 244Q178 229 192 236Q190 224 207 227Q217 214 230 225Q242 219 250 235L262 238L273 230L270 236L285 230L296 242Z" fill="#336c47" stroke="#396243"/>
	<path d="M53 236Q61 224 71 234L67 239L63 234L57 240ZM201 230Q211 214 228 226Q241 219 247 232L234 230L229 235L222 226L211 235L211 228Z" fill="#9abc55" stroke="none"/>
	"""
	v._svg("pines",326,245,cluster,1.15)
	v._svg("pines_far",326,245,_mist(cluster),1.0)
	v._svg("hay",164,101,"""
	<g stroke="#975028" stroke-width="3.6">
	<path d="M99 35Q137 30 145 38Q166 55 156 85L145 96H82Z" fill="#f29526"/>
	<circle cx="95" cy="65" r="31" fill="#ffd14f"/>
	<path d="M109 73Q101 88 86 79Q69 61 85 51Q105 41 110 61Q107 76 94 72Q88 69 91 61" stroke="#bb813d"/>
	<path d="M41 8Q79 0 101 10Q132 38 114 76L95 95H42Z" fill="#ed8222"/>
	<path d="M56 8Q94 5 103 13L115 35L107 32L110 42L85 27Z" stroke="none" fill="#fcb944"/>
	<path d="M79 71L112 78L94 94L53 94Z" fill="#bb6532" stroke="none"/>
	<path d="M73 9L90 17L76 16M86 35L114 42M85 70L101 71" stroke="#f8c35d" stroke-width="4"/>
	<ellipse cx="46" cy="51" rx="43" ry="44" fill="#ffe85a"/>
	<path d="M50 86Q14 79 15 51Q19 15 52 16Q91 22 74 61Q60 82 35 70Q17 52 36 34Q53 23 62 45Q64 58 47 60L45 49"/>
	</g>
	<path d="M81 14Q96 29 96 54L93 78M113 79H129M32 13L29 6M66 81L69 91" stroke="#955631" stroke-width="3"/>
	<path d="M28 28L32 25M27 72L36 76M53 23L58 24M34 41L37 38M70 56L73 48" stroke="#fff897" stroke-width="4"/>
	<path d="M26 26L21 23M65 36L74 33M15 66L30 65M86 71L80 64" stroke="#fff1a7" stroke-width="4"/>
	""")
	v._svg("flowers",134,85,"""
	<g stroke="#31603e" stroke-width="3.45">
	<path d="M29 80L24 40M75 81L65 23M97 80L117 47"/>
	<path d="M69 62Q45 57 42 39Q65 44 69 62Q75 43 90 43Q87 62 69 62ZM102 70Q100 56 85 55Q86 68 102 70Q113 57 129 63Q115 74 102 70ZM29 68L8 54Q8 68 29 68L46 58Q43 69 29 68Z" fill="#7ea647" stroke-width="1.5"/>
	</g>
	<path d="M44 26L48 21L44 13L50 12L56 5L63 9L69 2L74 9L82 7L81 14L86 21L79 27L81 35L73 36L67 44L61 39L52 43L51 35L44 34Z" fill="#ffda3d" stroke="#98401e" stroke-width="3.45"/>
	<g fill="#ffba32" stroke="#94442d" stroke-width="3.45"><circle cx="23" cy="37" r="16"/><circle cx="115" cy="39" r="13"/></g>
	<g fill="#78442c" stroke="#ef7f29" stroke-width="4"><circle cx="23" cy="37" r="10"/><circle cx="64" cy="22" r="13"/><circle cx="115" cy="39" r="8"/></g>
	""")
	v._svg("stones",216,97,"""
	<path d="M1 89L18 62L69 56L87 77L55 96Z M64 94L57 49L72 26L114 15L162 46L165 89Z M152 93L166 65L192 63L214 76L208 95Z" fill="#b79973" stroke="#624e53" stroke-width="3.2"/>
	<path d="M74 26L114 15L161 46L102 52L57 49ZM4 88L18 62L67 57L42 76ZM154 90L166 65L193 63L184 76Z" fill="#ead2a0" stroke="none"/>
	<path d="M104 52L160 46L164 89L127 92ZM53 93L69 61L76 89L65 94ZM188 96L192 83L214 76L208 95Z" fill="#937562" stroke="none"/>
	<path d="M39 59L24 32L43 44L51 14L57 42L69 33L60 57Z" fill="#7d9d5a" stroke="#3f6a4b" stroke-width="3.2"/>
	""")
	v._svg("trawler",258,156,"""
	<path d="M28 117L10 97L101 102L247 82L218 129L173 145L52 144Z" fill="#e74635" stroke="#41374b" stroke-width="5"/>
	<path d="M32 117L204 108L235 98L243 89L100 105L20 102Z" fill="#fcf5cb" stroke="none"/>
	<path d="M22 96H59V51L129 48L145 94L95 100Z" fill="#efe9c7" stroke="#343e5c" stroke-width="5"/>
	<path d="M68 63H86V79H68ZM95 63H111V78H95ZM119 62H126L132 77H119Z M45 42H132V53L45 56Z" fill="#2d6c8c" stroke="#343e5c" stroke-width="5"/>
	<path d="M91 46L89 4L220 88M176 93L176 31L225 85M38 104V76L58 73" stroke="#373c5a" stroke-width="5"/>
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


func _mist(svg:String) -> String:
	# Zamiana palety tylko podczas przygotowania ilustracji.
	var fog=svg.replace("#288e61","#58927a").replace("#204c48","#477d73")
	fog=fog.replace("#16715e","#457e72").replace("#22614e","#4b8476")
	fog=fog.replace("#6fc347","#83b56c").replace("#b7ed57","#b8d97f")
	return fog.replace("#613e34","#605e53").replace("#394a3e","#406053")
