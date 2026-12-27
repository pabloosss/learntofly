extends RefCounted

# Wszystkie warstwy korzystają z jednej współrzędnej trasy. Punkty profilu,
# odcień zbocza i gatunek drzewa zależą od miejsca, nie od pozycji gracza.
const World = preload("res://world/World.gd")
const DENSITY = World.TRACK_PIXELS
# Obiekty na jednym zboczu dzielą z nim przesunięcie kamery.
const FARM = .19
const GROVE = .31
const VERGE = .48
const Camera = preload("res://view/camera/FlightCamera.gd")
const CENTER = Camera.CRUISE_X
const STEP = 24.0
# Kadr 16:9 dodaje po trzy odcinki siatki po bokach widoku 1280 × 800.
const SIDE_STEPS = 3
const VIEW_LEFT = -SIDE_STEPS*STEP
const VIEW_RIGHT = 1280.0-VIEW_LEFT
const SAMPLES = 57+2*SIDE_STEPS
# Kolejno od horyzontu po wierzch i spód ziemi.
const MEADOW = [Color("#96cacc"),Color("#529f96"),Color("#8ed049"),Color("#c4e94b"),Color("#5dbc40"),Color("#95da44"),Color("#177254")]
const WHEAT = [Color("#aac7ad"),Color("#98b786"),Color("#cdd980"),Color("#ffda5b"),Color("#fbb649"),Color("#abcf4e"),Color("#4f9450")]
const FOREST = [Color("#86b5b8"),Color("#538e94"),Color("#43957d"),Color("#63bc62"),Color("#238d59"),Color("#74ce54"),Color("#126956")]
const COAST = [Color("#a3c5b8"),Color("#88b6a0"),Color("#a7cf86"),Color("#c7e478"),Color("#9ad267"),Color("#99d749"),Color("#709d57")]
const CHALK = [Color("#a1baae"),Color("#9ab59d"),Color("#e3ce9e"),Color("#acc875"),Color("#a4b570"),Color("#c5d578"),Color("#91795e")]
const SAND = [Color("#e6ae86"),Color("#d47b56"),Color("#ffd674"),Color("#ed8e44"),Color("#ffd971"),Color("#ffc454"),Color("#b75a42")]
const GARDEN = [Color("#edc68d"),Color("#deaf71"),Color("#bec576"),Color("#8cbe70"),Color("#64a877"),Color("#afcf6a"),Color("#548e5f")]
const FROST = [Color("#97bddc"),Color("#618fbe"),Color("#a7d6e8"),Color("#92bfdb"),Color("#c8e7f2"),Color("#ecfafd"),Color("#7cb9e3")]
const FJORD = [Color("#515b91"),Color("#344576"),Color("#48869f"),Color("#3a9aa9"),Color("#8ccad2"),Color("#d2f3ff"),Color("#499ac6")]
const GLACIER = [Color("#a7addc"),Color("#827ac4"),Color("#bfcff8"),Color("#9fb7e7"),Color("#e7eafe"),Color("#fffafa"),Color("#91a5e1")]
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
	position_m = World.track_m(v.f.x,v.dist_scale)
	offset = v.origin-CENTER
	south = v.f.act==2
	start = World.water_start(v.f.act)
	end = World.water_end(v.f.act)
	# Z bliska plany przesuwają się w dół razem z kamerą. W miarę wznoszenia
	# patrzymy coraz dalej, więc ich ruch maleje płynnie do 35% tempa.
	# Nie zmieniamy skali, położenia wzdłuż trasy ani poziomu kolizji.
	var rise=maxf(0.0,v.rise)
	lift = rise*(.35+.65/(1.0+rise/490.0))
	horizon = 512.0+lift*.105

func project(m:float, rate:float):
	return World.screen_x(m,position_m,CENTER+offset*rate,DENSITY*rate)

func meter(x:float, rate:float):
	return World.meter_at(x, position_m, CENTER + offset * rate, DENSITY * rate)

# Margines obejmuje cały rysunek, jego losowe przesunięcie i animację.
# Kotwice młynów nie są już obliczane z widoczności sąsiedniej stodoły.
func _cells(spacing:float,rate:float,pad:float=240.0):
	return range(floori(meter(VIEW_LEFT-pad,rate)/spacing),ceili(meter(VIEW_RIGHT+pad,rate)/spacing)+1)

func _sea_at(m:float,width:float):
	return smoothstep(start-width,start+width,m)-smoothstep(end-width,end+width,m)

func _tone(m:float,j:int)->Color:
	if south:
		if m<start:return GARDEN[j].lerp(SAND[j],smoothstep(start-420,start-35,m))
		if m<end:return SAND[j].lerp(FROST[j],smoothstep(start+50,end-120,m))
		if m<World.FJORDS+480:return FROST[j].lerp(FJORD[j],smoothstep(World.FJORDS-480,World.FJORDS+480,m))
		return FJORD[j].lerp(GLACIER[j],smoothstep(World.GLACIER-560,World.GLACIER+560,m))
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
	if south and m>end:
		var fjord=smoothstep(World.FJORDS-500,World.FJORDS+400,m)-smoothstep(World.GLACIER-400,World.GLACIER+500,m)
		swell=lerpf(swell*.71,1.58*absf(swell)-1.0,fjord)
	elif not south and m>4200:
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
	if band.first!=first or band.polar!=v.region.polar or band.south!=south:
		band.first=first
		band.polar=v.region.polar
		band.south=south
		var gold=Color("#ffdd85").lerp(Color("#dcf5ff"),v.region.polar)
		var shade=Color("#315866").lerp(Color("#637bba"),v.region.polar)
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
	_islands(v)
	if not south:_harbour(v)
	_headlands(v)
	if horizon<804:_yachts(v)
	_ridge(v,2,FARM,497+lift*.176,27,130,495,1.3)
	if south:_cliffs(v)
	else:
		_fieldwork(v,false)
		_orchards(v)
		_fields(v)
	if south:
		if position_m<start+180:_resort(v)
	else:_dunes(v)
	_ridge(v,3,GROVE,569+lift*.337,20,72,318,4)
	if south:
		_stations(v)
		_shoreline(v)
	else:_groves(v)
	_ridge(v,4,VERGE,618+lift*.626,15,29,270,8)
	_haze(v)
	_verge(v)
	if south:_near_shore(v)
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
	var tint=Color("#d4f1f3").lerp(Color("#648fb6"),v.region.polar)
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
	if y>(1230 if south else 1080):return
	for i in _cells(211,.074,548.0):
		var m=i*211.0
		if south:
			if m<end-610:continue
		elif m<705 or m>1540:continue
		var s=.82+.48*v._rand(i+61)
		var x=project(m,.074)
		if south:
			var fjord=smoothstep(World.FJORDS-500,World.FJORDS+400,m)-smoothstep(World.GLACIER-400,World.GLACIER+500,m)
			s*=.78+.73*fjord
			# Uskoki południowego masywu. Skala i barwa należą do
			# konkretnego szczytu, niezależnie od pozycji kamery.
			if i%3!=0:
				var dusk=smoothstep(World.GLACIER-800,World.POLAR_GOAL,m)
				var tint=Color.WHITE.lerp(Color("#ffd8f2"),dusk)
				v._blit("icefall",x-270*s,y-225*s,540*s,225*s,tint)
				continue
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
		return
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
	var blue=Color("#33d9cd").lerp(Color("#347fa7"),v.region.polar)
	var deep=Color("#084a97").lerp(Color("#1b345f"),v.region.polar)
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
	var sheen=_bay(meter(sun,.123))*(.62-.48*v.region.polar)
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
			if south:y+=lift*(rate-.105)
			if y>820:continue
			var size=scale_x*(.62+.51*v._rand(seed+38))
			var alpha=(.52+.16*sin(v.clock+seed))*a
			var wide=427*size
			if depth>=2 and posmod(i+depth,3)==1:
				v._blit("whitecap",x-wide*.5,y-21*size,wide,49*size,Color(1,1,1,alpha))
			else:
				v._blit("wavelet",x-wide*.5,y-7*size,wide,29*size,Color(1,1,1,alpha))
	# Krótkie, poziome błyski na wodzie. Słońce nie ciągnie za sobą tafli.
	for i in 23:
		var d=v._rand(24+i)
		var x=CENTER+fposmod(v._rand(28+i)*1780-v.travel*(.135+.26*d),1780.0)-740
		var y=horizon+7+151*d+sin(2.1*v.clock+63*i)*2
		if south:y+=lift*(.03+.26*d)
		if y>806:continue
		var width=7+v._rand(i+8)*65
		var a=_bay(meter(x,.123))*(.36+.19*sin(i+v.clock*3.1))
		v._line(x,y,x+width,y,Color(.87,.99,1,a),1.3+d)

# Dachy są widoczne jeszcze przez chwilę, gdy tafla jest już pod kadrem.
func _islands(v):
	if horizon>913:return
	if south:
		for i in _cells(191,.074,320):
			var m=(i+.48*v._rand(i+59))*191
			if m<start+130 or m>end-400:continue
			var x=project(m,.074)
			var s=.55+.65*v._rand(i+80)
			if m<lerpf(start,end,.48):
				v._blit("isle",x-216*s,horizon-84*s,432*s,88*s,Color("#d4f1f3"))
				v._blit("palm",x-24*s,horizon-142*s,70*s,99*s,Color("#bfdbd0"))
			else:
				v._blit("ice",x-160*s,horizon-169*s,320*s,200*s,Color("#b8d5f1"))
		return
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

# Pałac stoi przy wyjeździe z oazy. Dalsze palmy i wieża nad oceanem
# pozostają przy swoich zboczach również przy zawracaniu.
func _resort(v):
	if 536+lift*.176>1112:return
	for m in [-98,35,286,558,792]:
		var x=project(m,FARM)
		if x<VIEW_LEFT-305 or x>VIEW_RIGHT+305:continue
		var y=_farm_y(m)+36
		if m==792:
			_shade(v,x,y-3,172)
			v._blit("lighthouse",x-66,y-224,132,227)
			v._dot(x,y-179,4.0+1.6*sin(v.clock*2),Color("#fff6b8"))
		else:
			_shade(v,x,y-3,406)
			v._blit("palace",x-202,y-214,404,217)
	for i in _cells(32,FARM):
		var m=(i+.5*v._rand(i+22))*32
		if m>start-80:continue
		var s=.44+.28*v._rand(i)
		v._blit("palm",project(m,FARM)-88*s,_farm_y(m)+43-231*s,176*s,250*s,Color("#c7dca8"))
	for i in _cells(109,FARM,438):
		var m=i*109
		if m>start-180:continue
		var x=project(m,FARM)
		v._blit("spring",x-416,_farm_y(m)+40,832,54)

func _dunes(v):
	var y=536+lift*.176
	if y>1112:return
	for m in [4450,4550,4685,4900,5100,5260,5580,5690]:
		var x=project(m,FARM)
		y=_farm_y(m)+41
		if x<VIEW_LEFT-180 or x>VIEW_RIGHT+270:continue
		_shade(v,x,y-3,296)
		v._blit("mesa",x-154,y-128,309,131,Color("#f9dcc4"))
	for m in [5792,6035,6314]:
		var x=project(m,FARM)
		y=_farm_y(m)+39
		if x<VIEW_LEFT-240 or x>VIEW_RIGHT+370:continue
		_shade(v,x,y-3,406)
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
		var x=project(m,GROVE)
		if x<VIEW_LEFT-624 or x>VIEW_RIGHT+624:continue
		v._blit("spring",x-610,water_y-17,1220,74)
		for j in 3:
			var size=.61+.24*v._rand(m+j)
			v._blit("palm",x-546+j*82,water_y+11-235*size,176*size,250*size)

func _stations(v):
	# Stacja stoi na grzbiecie o tej samej głębokości. Cień przestał
	# przesuwać się w poprzek zbocza podczas zmian wysokości.
	if 566+lift*.337<=1020:
		for i in _cells(249,GROVE,324):
			var m=i*249.0+53.0*(v._rand(i+1177)-.5)
			if m<end or (i%3!=0 and m<World.GLACIER):continue
			var x=project(m,GROVE)
			var y=_grove_y(m)+12
			_shade(v,x,y-3,350)
			v._blit("station",x-175,y-184,350,189)

func _cliffs(v):
	if 497+lift*.176>1090:return
	if position_m<World.FJORDS-800 or position_m>World.GLACIER+800:return
	for i in _cells(86,FARM,376):
		var m=i*86
		if m<World.FJORDS-300 or m>World.GLACIER+320:continue
		var x=project(m,FARM)
		var s=.66+.45*v._rand(i+735)
		var floor_y=_farm_y(m)+29
		v._blit("arch" if i%4==0 else "chalk",x-325*s,floor_y-220*s,650*s,220*s,Color("#89c4e7"))
		v._blit("ice",x+115*s,floor_y-104*s,190*s,118*s,Color("#d6edff"))

func _verge(v):
	# Drzewa i płot stoją na bliższym stoku. Sam tor lotu, rampa
	# i linia brzegu zostają przypięte do fizycznego poziomu ziemi.
	var ground=v.camera.FLOOR_Y+lift*.626
	if ground>1170:return
	if south:
		for i in _cells(39,VERGE):
			var m=39*i+12.0*(v._rand(323+i)-.5)
			if m<end:continue
			var size=.52+v._rand(89+i)*.76
			if m>World.GLACIER:size*=.42
			var x=project(m,VERGE)
			var base=_edge_y(m)+39
			_shade(v,x,base,279*size)
			v._blit("ice",x-160*size,base-173*size,320*size,200*size)
			v._blit("snow_drift",x-113*size,base-42*size,252*size,54*size)
		if position_m>start+80:return
		for i in _cells(28,VERGE):
			var m=(i+.62*v._rand(i+209))*28
			if m>start-20:continue
			var x=project(m,VERGE)
			var s=.54+v._rand(i+42)*.58
			var y=_edge_y(m)+29
			_shade(v,x,y-3,154*s)
			v._blit("palm",x-88*s,y-235*s,176*s,250*s)
			v._blit("tussocks",x-72*s,y-13*s,144*s,25*s)
		return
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
	ground=v.camera.FLOOR_Y+lift*.626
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
			elif posmod(i,3)==0:v._blit("sunflowers",x-74*s,ground-9-103*s,147*s,113*s)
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

func bounds(_v,x_min:float=0.0,x_max:float=1280.0):
	var left=project(start,1.0)
	var right=project(end,1.0)
	return Vector2(clampf(left,x_min,x_max),clampf(right,x_min,x_max))

func _surface(v):
	var y=v.ground-10
	var wet=bounds(v,VIEW_LEFT,VIEW_RIGHT)
	var wave=Color("#20d7c7").lerp(Color("#3aa7b6"),v.region.polar)
	var deep=Color("#13589e").lerp(Color("#243970"),v.region.polar)
	if wet.x>VIEW_LEFT or wet.y<VIEW_RIGHT:
		# Każdy punkt podłoża zabiera ze sobą swój kolor, również po nawrocie.
		for i in SAMPLES:
			var x=VIEW_LEFT+i*STEP
			var m=meter(x,1.0)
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
	var start_m=meter(VIEW_LEFT,1.0)
	var last_m=meter(VIEW_RIGHT,1.0)
	# Pas trawy zajmuje do 329 px, czyli niemal trzy odcinki podłoża.
	var pad=ceili(329.0/(3*DENSITY))
	for i in range(floori(start_m/3)-pad,ceili(last_m/3)+1):
		var m=i*3.0
		var x=project(m,1.0)
		var width=3*DENSITY
		var water=m+1.5>start and m+1.5<end
		var bank=absf(m-start)<4.0 or absf(m-end)<4.0
		var upper=_tone(m,5)
		var lower=_tone(m,6)
		var grass=m<start-215 if south else m<1950 or (m>3970 and m<4370) or m>5860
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
		var x=project(m,1.0)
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

# Pomiędzy przystanią i lodowcem zawsze jest coś na średnim planie.
# Dobór dekoracji zależy od położenia obiektu, nigdy od strefy pilota.
func _shoreline(v):
	if 569+lift*.337>1040:return
	for i in _cells(23,GROVE,203):
		var m=(i+.54*v._rand(i+771))*23.
		var x=project(m,GROVE)
		var s=.55+.47*v._rand(270+i)
		if m<start-34:
			var base=_grove_y(m)+21
			if posmod(i,3)==1:
				_shade(v,x,base,183*s)
				v._blit("parasols",x-100*s,base-140*s,200*s,146*s)
			else:
				v._blit("tussocks",x-130*s,base-23*s,260*s,41*s)
				if i%2==0:v._blit("palm",x-76*s,base-189*s,145*s,198*s,Color("#deebc2"))
		elif m>end+24:
			var base=_grove_y(m)+24
			v._blit("snow_drift",x-146*s,base-48*s,292*s,60*s)
			if posmod(i,4)==1:
				v._blit("ice",x-89*s,base-100*s,179*s,112*s,Color("#c1ddf5"))
			elif i%9==1:
				v._blit("rookery",x-75*s,base-86*s,151*s,77*s)
		elif m>start+12 and m<end-12:
			var y=595+lift*GROVE+v._rand(i+81)*37
			if y>890:continue
			if v._rand(i+419)<smoothstep(start+400,end-120,m):
				v._blit("snow_ledge",x-124*s,y-48*s,248*s,78*s)
				if i%5==1:v._blit("rookery",x-76*s,y-90*s,156*s,79*s)
			else:
				v._blit("wavelet",x-152*s,y,304*s,22*s,Color("#d4f7ffbc"))

# Przedpole wypełnia lukę pomiędzy zboczem (48%) a powierzchnią (100%).
# Nie mnożymy drogi przez prędkość. Zmienia się tylko kontrast detalu.
const NEAR=.71
func _near_shore(v):
	var floor_y=645.+v.rise*NEAR
	if floor_y>920.:return
	var soft=smoothstep(23.,72.,v.camera_speed)
	var tint=Color(1.,1.,1.,.96-.32*soft)
	for i in _cells(12.,NEAR,162.):
		var m=(i+.60*v._rand(i+630))*12.
		var x=project(m,NEAR)
		if x<VIEW_LEFT-147 or x>VIEW_RIGHT+147:continue
		var y=floor_y+9.*v._rand(i+189)
		var s=.59+.37*v._rand(i+429)
		if m>start and m<end:
			var bob=(sin(2.4*v.clock+i) if v.motion else 0.)
			if posmod(i,5)==1:
				v._move_canvas(x,y+3*bob,.09*bob,s)
				v._blit("channel_buoy",-34,-96,68,106,tint)
				v._reset()
			elif v._rand(i+328)<smoothstep(start+790,end-20,m)*.68:
				v._blit("snow_ledge",x-124*s,y-49*s,248*s,78*s,tint)
			v._blit("wavelet",x-127*s,y-5+2*bob,254*s,21*s,tint)
		elif m<start:
			if m<start-210:
				v._blit("tussocks",x-140*s,y-34*s,280*s,48*s,tint)
			else:
				v._blit("stones",x-54*s,y-36*s,108*s,48*s,Color("#ffe6c3",tint.a))
		else:
			if posmod(i,4)==2:
				# Tyczki szlaku ze zginającym się proporczykiem.
				var h=92.*s
				var flutter=(sin(5.*v.clock+i) if v.motion else 0.)
				v._line(x,y,x,y-h,Color("#305270",tint.a),5.*s)
				v._line(x,y-.45*h,x,y-.66*h,Color("#fc7345",tint.a),5.*s)
				v._move_canvas(x,y-h,0.,s)
				v._poly([0,2,-23,6+flutter*3,-47,4+flutter*7,-35,16+flutter*6,-48,28+flutter*6,-21,25+flutter*4,0,22],Color("#ff7243",tint.a),Color("#713851",tint.a),2.6)
				v._line(-8,6,-8,18,Color("#fff2af",tint.a),4.)
				v._reset()
			v._blit("snow_drift",x-146*s,y-47*s,292*s,60*s,tint)
