extends RefCounted

## Each layer samples the same camera displacement in both axes.
## Motion is a function of distance travelled, never of frame count.
const World = preload("res://world/World.gd")
const SPACE = World.SPACE_HEIGHT
const ICE = Color("#dcf5ff")
var trail: Array[Vector3] = []
var outlets: Array[Vector4] = []
var last_travel=0.0
var last_rise=0.0
var flow_dir=Vector2.RIGHT
var dots = PackedVector3Array()
var was_in_space = false
var entered = -10.0

# Stałe indeksy siatek. Co klatkę zmieniają się tylko pozycje i kolory.
var curtains=PackedInt32Array()
var glow_faces=PackedInt32Array()
var belt_faces=PackedInt32Array()
var belt_uv=PackedVector2Array()
var curtain_x=range(-88,1370,16)
const CURTAIN_COLORS=[Color("#6af8b9"),Color("#73dbff"),Color("#e79dff")]

# Stała topologia. Dwa grzbiety mają ten sam rozstaw próbek w poziomie.
const STREAK_COUNT = 51
var streak_faces = PackedInt32Array()
var streak_points = PackedVector2Array()
var streak_colors = PackedColorArray()
var horizon_x = range(-84,1380,12)
var horizon_faces = PackedInt32Array()
var horizon_points = PackedVector2Array()

func _init():
	horizon_points.resize(horizon_x.size() * 2)
	for i in horizon_x.size():
		var k = i * 2
		horizon_points[k + 1] = Vector2(horizon_x[i],985)
		if i > 0:
			horizon_faces.append_array(PackedInt32Array([k-2,k-1,k,k,k-1,k+1]))
	streak_points.resize(STREAK_COUNT * 6)
	streak_colors.resize(STREAK_COUNT * 6)
	for i in STREAK_COUNT:
		var k = i * 6
		streak_faces.append_array(PackedInt32Array([k,k+1,k+3,k+3,k+1,k+4,k+1,k+2,k+5,k+1,k+5,k+4]))

	for i in range(1,curtain_x.size()):
		var k=i*3
		curtains.append_array(PackedInt32Array([k-3,k-2,k,k,k-2,k+1,k-2,k-1,k+1,k+1,k-1,k+2]))
	for i in range(1,49):
		for j in range(1,7):
			var k=i*7+j
			glow_faces.append_array(PackedInt32Array([k-8,k-7,k-1,k-1,k-7,k]))
	for i in 57:
		belt_uv.append(Vector2(i/56.0,0))
		belt_uv.append(Vector2(i/56.0,1))
		if i>0:
			var k=i*2
			belt_faces.append_array(PackedInt32Array([k-2,k-1,k,k,k-1,k+1]))
	# Stable near and far reference points, kept separate from simulation RNG.
	var rng = RandomNumberGenerator.new()
	rng.seed = 71946
	for i in 298:
		dots.append(Vector3(rng.randf(),rng.randf(),rng.randf()))

func clear_trail():
	trail.clear()
	outlets.clear()
	was_in_space=false
	entered=-10.0

# Pierwsze pułapy są w metrach, wyższe w ułamkach progu z World.
# Ta sama funkcja prowadzi nas z powrotem przez wszystkie piętra nieba.
func zone_at(h:float,land:String)->String:
	if h>=SPACE:return "Kosmos"
	if h>=.90*SPACE:return "Krawędź kosmosu"
	if h>=.70*SPACE:return "Pod gwiazdami"
	if h>=.40*SPACE:return "Stratosfera"
	if h>=.15*SPACE:return "Wysokie chmury"
	if h>=128:return "Nad chmurami"
	if h>=31:return "W chmurach"
	return land

func paint(v,h):
	var altitude=h/float(SPACE)
	var clear=smoothstep(60,2280,v.rise)
	var upper=smoothstep(.04,.40,altitude)
	var twilight=smoothstep(.36,.86,altitude)
	var orbit=smoothstep(.76,1.08,altitude)
	var night=v.region.polar*(1.0-smoothstep(.08,.51,altitude))
	# Każdy punkt trasy ma stałe światło. Po zawróceniu zmierzch nad
	# piaskiem i chłodniejsze światło nad lasem wracają w tych samych miejscach.
	var m=World.track_m(v.f.x,v.dist_scale)
	var grove=0.0 if v.f.act==2 else smoothstep(460,1050,m)*(1.0-smoothstep(1390,1870,m))
	var amber=v.region.desert*(1.0-v.region.oasis*.64)
	var high=Color("#127abe").lerp(Color("#335fab"),grove)
	var mid=Color("#7adef7").lerp(Color("#60c5d6"),grove)
	var low=Color("#ffecbf").lerp(Color("#f4e3bf"),grove)
	high=high.lerp(Color("#1366b8"),v.region.sea).lerp(Color("#8a5da5"),amber)
	mid=mid.lerp(Color("#67e3ed"),v.region.sea).lerp(Color("#ffac70"),amber)
	low=low.lerp(Color("#ecfff3"),v.region.sea).lerp(Color("#ffe796"),amber)
	high=high.lerp(Color("#166db6"),clear).lerp(Color("#173880"),upper)
	mid=mid.lerp(Color("#75c6e8"),clear).lerp(Color("#357fc1"),upper)
	low=low.lerp(Color("#d7eff8"),clear).lerp(Color("#a9e3f1"),upper)
	high=high.lerp(Color("#111c44"),night).lerp(Color("#251d57"),twilight).lerp(Color("#080b26"),orbit)
	mid=mid.lerp(Color("#24537e"),night).lerp(Color("#3a448a"),twilight).lerp(Color("#191c52"),orbit)
	low=low.lerp(Color("#88b8c2"),night).lerp(Color("#489dd5"),twilight).lerp(Color("#203277"),orbit)
	# Zorza przechodzi w różowy brzask nad lodowcem. Zmiana koloru
	# zależy od położenia na mapie i wygasa przy wejściu w stratosferę.
	if night>0:
		var fjord=night*smoothstep(World.FJORDS-960,World.FJORDS+890,m)
		var dawn=night*smoothstep(World.GLACIER-1100,World.POLAR_GOAL,m)
		high=high.lerp(Color("#23154d"),fjord).lerp(Color("#443390"),dawn)
		mid=mid.lerp(Color("#11597a"),fjord).lerp(Color("#a975bc"),dawn)
		low=low.lerp(Color("#64efd2"),fjord).lerp(Color("#ffce98"),dawn)
	var line=468+237*smoothstep(0,7700,v.rise)+94*upper
	# Łagodna krzywa światła przy horyzoncie. Najjaśniejszy pas zajmuje
	# mniej miejsca w zenicie, a nad morzem dodaje chłodne odbicie.
	var sky=high.lerp(mid,.53)
	var glow=mid.lerp(low,.62)
	v._grad(0,line*.33,high,sky)
	v._grad(line*.33,line*.23,sky,mid)
	v._grad(line*.56,line*.21,mid,glow)
	v._grad(line*.77,line*.23,glow,low)
	v._grad(line,804-line,low,low.lerp(Color("#fdf0be"),.08*(1.0-upper)))
	if night>.001:_aurora(v,night)
	var sun=(.98-.19*upper)*(1.0-night)*(1.0-smoothstep(.35,.76,altitude))
	if sun>.002:_sun(v,altitude,sun)
	var stars=maxf(night,smoothstep(.53,1.02,altitude))
	if twilight>.002:_galaxy(v,twilight,orbit)
	if stars>.001:_stars(v,stars)
	if altitude>.56:_earth(v,altitude)
	if altitude>.78:_orbit(v,altitude)
	_horizon(v,night,low)
	if altitude<.96:_clouds(v,altitude,night)
	var flock=1.0-smoothstep(.35,.8,v.region.polar)
	if flock>.002:_flock(v,flock)
	v.zone=zone_at(h,v.zone)
	if h>=SPACE and not was_in_space:
		entered=v.clock
		was_in_space=true

func _sun(v,altitude,a):
	# Źródło światła jest dużo dalej niż góry i obłoki. Przemierza
	# niebo tylko o ułamek szerokości ekranu w całym pierwszym akcie.
	var x=1022-104*atan(v.travel/105000.0)
	var y=125+55*smoothstep(0,13300,v.rise)+127*smoothstep(.16,.76,altitude)
	var amber=v.region.desert*(1.0-v.region.oasis*.64)
	var size=47+14*amber
	var flare=Color("#ffe9ad").lerp(Color("#ffaf58"),amber)
	v._blit("sky_glow",x-806,y-571,1612,1142,Color(flare,.51*a))
	v._blit("sky_rays",x-865,y-12,966,654,Color(1,.96,.78,.165*a))
	v._blit("sky_glow",x-214,y-214,428,428,Color(1,.9,.57,.79*a))
	v._blit("sun_disk",x-size*2,y-size*2,size*4,size*4,Color(1,1.0-.09*amber,1.0-.35*amber,a))

func _galaxy(v,dusk,orbit):
	# Kąt widzenia odległych obiektów zmienia się monotonnie. Nawet przy
	# bardzo długim locie poziomym nie zawracają ani nie falują w pionie.
	var y=112+125*atan(v.rise/135000.0)
	var x=633-157*atan(v.travel/156000.0)
	v._move_canvas(x,y,-.36,1.0)
	v._blit("nebula",-1300,-288,2600,576,Color(1,1,1,.31*dusk+.54*orbit))
	v._reset()

func _aurora(v,opacity):
	for layer in 3:
		var pts=PackedVector2Array()
		var cols=PackedColorArray()
		var hue=CURTAIN_COLORS[layer]
		var base=192+33*layer+260*(1.0-exp(-v.rise/8200.0))
		for i in curtain_x:
			# Fałdy zorzy zostają nad tym samym miejscem. Sam czas
			# porusza tylko dolną krawędzią, bez poziomego dryfu.
			var u=(i+v.travel*.006)*.006+layer*.4
			var wave=7.*sin(v.clock*.79+layer+u*.36) if v.motion else 0.
			var y=base+52*sin(u*.58)+31*cos(u*1.6)+wave
			# Keep adjoining strips connected as the wave bends.
			pts.append(Vector2(i,-22))
			pts.append(Vector2(i,y))
			pts.append(Vector2(i,y+10))
			cols.append(Color(hue,0.0))
			cols.append(Color(hue,opacity*(.29+.082*cos(2.4*u)+.065*sin(6.7*u))))
			cols.append(Color(hue,0.0))
		RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),curtains,pts,cols)
	var my=133+190*(1.0-exp(-v.rise/11500.0))
	v._blit("sky_glow",842,my-182,364,364,Color(.63,.78,1,.26*opacity))
	v._blit("crescent",975,my-49,98,98,Color(1,1,.95,opacity))

func _flock(v,opacity):
	var ink=Color(v.DARK,opacity)
	for j in 3:
		var bx=fposmod(1104-v.travel*.133-v.clock*21+j*59+130,2710)-130
		var by=179+23*j+sin(v.clock*3+j)*6+v.rise*.133
		if by>840 or bx>1390:continue
		v._move_canvas(bx,by,.06,.84-j*.08)
		var sy=sin(5.15*v.clock+j*.94)*11-4
		v._poly([-26,2,-14,0,-10,-4,-3,-5,2,-2,18,3,7,2,2,5,-11,4],Color("#fffef1",opacity),ink,1.0)
		v._poly([-21,-1,-35,2,-20,1],Color("#d77442",opacity))
		v._poly([-4,-2,4,sy-2,21,sy-3,7,sy+3,0,2],Color(v.WHITE,opacity),ink,1.2)
		v._reset()

# Dalekie grzbiety nie zmieniają położenia przy przekraczaniu granic stref.
# Znikają za bliższymi pagórkami i chmurami albo pod dolną krawędzią.
func _horizon(v,night,low):
	if 270+v.rise*.008>800:return
	var haze=low.lerp(Color("#fff4d1"),.32*(1.0-night))
	var top=423+v.rise*.016
	v._grad(top-114,177,Color(haze,0),Color(haze,.49))
	v._grad(top+63,262,Color(haze,.49),Color(haze,0))
	# Rozległe, oświetlone od góry wypiętrzenia. Ich kształty,
	# rozmiary i odstępy wynikają z położenia w świecie.
	var tower_tint=Color.WHITE.lerp(Color("#ffc68e"),.97*v.region.desert).lerp(Color("#6080b1"),night)
	var rate=.031
	var d=v.travel*rate
	if v.rise*rate<710:
		for i in range(floori((d-856)/706),floori((d+1464)/706)+1):
			var k=i*23+792
			var x=i*706-d-107+260*v._rand(k)
			var w=465+210*v._rand(k+1)
			var h=179+126*v._rand(k+4)
			var y=446-h+v.rise*rate+v._rand(k+2)*36
			if x+w> -72 and x<1352 and y<800:
				v._blit("tower" if i%2==0 else "bank",x,y,w,h,Color(tower_tint,.74-.26*night))
	var clarity=(.84+.13*smoothstep(0,2300,v.rise))*(1.0-.88*v.region.sea)
	var color=Color.WHITE.lerp(Color("#ffad8b"),v.region.desert*.91).lerp(Color("#5472ad"),night)
	for j in 2:
		var speed=.008+.010*j
		var y=270+30*j+v.rise*speed
		if y>800:continue
		var width=1250+395*j
		var dist=v.travel*speed+671*j
		var first=floori((dist-72)/width)
		var x=width*first-dist
		var alpha=clarity*(.62+.19*j)
		while x<1352:
			v._blit("alps" if j==0 else "spurs",x,y,width,277,Color(color,alpha))
			x+=width
		if y+277<800:
			var foot=color*Color("#91bdc9")
			v._grad(y+277,95,Color(foot,alpha),Color(foot,0))
		# Doliny są bardziej zamglone niż grzbiety.
		v._grad(y+103,164,Color(haze,0),Color(haze,.29*clarity))
		v._grad(y+267,97,Color(haze,.29*clarity),Color(haze,0))
	var ridge=Color("#4f9e9d").lerp(Color("#cb8279"),v.region.desert)
	ridge=ridge.lerp(Color("#73b0c1"),v.region.sea).lerp(Color("#638fb1"),v.region.polar)
	var relief=1.0-.76*v.region.sea+.64*v.region.polar
	for j in 2:
		var speed=.029+.014*j
		var baseline=437+j*41+v.rise*speed
		if baseline>897:continue
		var tint=low.lerp(ridge,.56+.26*j).lerp(Color("#355882"),night*.85)
		for i in horizon_x.size():
			var x = horizon_x[i]
			var q=(x+v.travel*speed)/(147.0-21*j)+j*8
			var valley=.71*sin(q)+.32*sin(q*2.7+1.9)+.12*sin(q*5.2)
			var edge=baseline+relief*(28+6*j)*valley
			horizon_points[2*i] = Vector2(x,edge)
		var colors = PackedColorArray([Color(tint,.64+.16*j)])
		RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),horizon_faces,horizon_points,colors)


# Pokład chmur przecina zbocza. Wyżej spłaszcza się, a za jego grzbietem
# widać łuk Ziemi, zanim ostatnia ławica opuści dół ekranu.
func _deck(v,altitude,night):
	var high=smoothstep(.04,.59,altitude)
	var thin=smoothstep(.42,.83,altitude)
	var distant=Color("#bde0ef").lerp(Color("#658dc0"),thin).lerp(Color("#446a94"),night)
	var close=Color("#fffcf0").lerp(Color("#c8e3ff"),thin).lerp(Color("#6893b5"),night)
	var base=534+85*(1.0-exp(-v.rise/13000.0))+239*smoothstep(.56,.96,altitude)
	var a=smoothstep(650,2890,v.rise)*(1.0-.62*smoothstep(.57,.97,altitude))
	for j in 3:
		var rate=[.018,.046,.091][j]
		var width=[780,1020,1350][j]
		var x=fposmod(294*j-v.travel*rate+72,width)-width-72
		var height=(165+62*j)*(1.0-high*.58)
		var y=base+(69+high*10)*j-.37*height
		if y>800:continue
		var tint=distant.lerp(close,.5*j)
		while x<1352:
			v._blit("cloudbank",x,y,width,height,Color(tint,a))
			x+=width
		if y+height<800:
			var shade=tint*Color("#c1d9ec")
			v._grad(y+height,801-y-height,Color(shade,a),Color(shade,a))

# Obiekty mają własny pułap i ten sam współczynnik paralaksy w obu osiach.
# Pilot oraz zegary są rysowane później i naturalnie zasłaniają sylwetki.
func _lift(v,level):
	return v.camera.lift(World.elevation(level))

func _flyby(v,key,span,rate,phase,level,drift,angle,scale,opacity):
	if opacity<.002:return
	var size=v.art[key].get_size()/1.6*scale
	var edge=size.length()*.54
	var x=fposmod(phase-v.travel*rate+v.clock*drift+72,span)-edge-72
	var y=315+(v.rise-_lift(v,level))*rate+10*sin(.65*v.clock)
	if x>1352+edge or y< -edge or y>800+edge:return
	v._move_canvas(x,y,angle)
	v._blit(key,-.5*size.x,-.5*size.y,size.x,size.y,Color(1,1,1,opacity))
	v._reset()

func _clouds(v,altitude,night):
	var light=1.0-.65*night
	_deck(v,altitude,night)
	# Każdy przedział określa dno, początek i koniec gęstych chmur
	# oraz górną granicę pasma w układzie kamery.
	var puffs=Vector4(0,0,_lift(v,.091*SPACE),_lift(v,.34*SPACE))
	var wisps=Vector4(_lift(v,25),_lift(v,160),_lift(v,.46*SPACE),_lift(v,.79*SPACE))
	_cloud_layer(v,puffs,Vector2(.041,.072),818,523,102,Vector2(.43,.75),light*.63,41)
	_flyby(v,"balloon",2450,.29,1390,88,0,.06*sin(v.clock*1.6),.82,.91*(1.0-night))
	_flyby(v,"airship",2130,.128,1180,352,10,.018*sin(v.clock*.8),.9,.89*light)
	_flyby(v,"airliner",2270,.07,-465,SPACE*.242,138,-.11,1.05,.86*light)
	_flyby(v,"probe",1863,.041,1610,SPACE*.49,0,.068*sin(v.clock),.72,.88)
	# Pasmo średnie i pierwsze bliskie obłoki można mijać już nad rampą.
	puffs.x=_lift(v,5)
	puffs.y=_lift(v,16)
	_cloud_layer(v,puffs,Vector2(.10,.16),1274,659,182,Vector2(.84,1.17),light*.79,851)
	_cloud_layer(v,puffs,Vector2(.21,.28),1772,958,1,Vector2(1.29,1.68),light*.33,607)
	_cloud_layer(v,wisps,Vector2(.063,.096),843,272,236,Vector2(.54,.79),light*.58,53,true)
	_cloud_layer(v,wisps,Vector2(.13,.19),1120,511,154,Vector2(1.08,1.63),light*.56,301,true)
	wisps.x=_lift(v,6)
	wisps.y=_lift(v,18)
	_cloud_layer(v,wisps,Vector2(.24,.33),1530,704,158,Vector2(1.51,2.1),light*.25,207,true)

# Głębokość przypisana do konkretnego rzędu obłoków wyznacza rozmiar
# i współczynnik przesunięcia w obu osiach. Zmiana prędkości nie przesuwa
# chmury na inną warstwę. Po nawrocie wracamy do tego samego kadru.
func _cloud_layer(v, band: Vector4, flow: Vector2, space_x: float, space_y: float,
		start: float, sizes: Vector2, alpha: float, seed_id: int, wisp: bool = false) -> void:
	if alpha<=.005:return
	var max_height := (41 if wisp else 156)*sizes.y*1.11
	if v.rise>band.w+(420.0+max_height*.5)/flow.x:return
	if band.y>0 and v.rise<band.x-(380.0+max_height*.5)/flow.x:return
	# Zakres rzędów w układzie świata. Odległy rząd (flow.x) obejmuje
	# największy obszar. Margines uwzględnia rozrzut i rozmiar ilustracji.
	var mean := (flow.x+flow.y)*.5
	var mid: float = 380.0-start-v.rise*mean
	var pad := space_y*.24+(420.0+max_height*.5)*mean/flow.x
	var tint=Color.WHITE.lerp(Color("#ffbb8c"),.91*v.region.desert).lerp(Color("#8ec4ef"),v.region.polar*.71)
	for row in range(ceili((mid-pad)/space_y),floori((mid+pad)/space_y)+1):
		var depth: float = v._rand(row*131+seed_id+7907)
		var rate := lerpf(flow.x,flow.y,depth)
		var size := lerpf(sizes.x,sizes.y,depth)
		var spacing := space_x*rate/mean
		var margin := (153 if wisp else 171)*size*1.05+2
		var ox: float = v.travel*rate-spacing*v._rand(row+seed_id)
		for col in range(ceili((ox-72-margin)/spacing-.35),floori((1352+ox+margin)/spacing)+1):
			var k: int = seed_id+row*7907+col*13
			var x=(col+.35*v._rand(k+5))*spacing-ox
			var jitter=(v._rand(k+1)-.5)*space_y*(.48 if wisp else .34)
			var level=(380.0-start-row*space_y-jitter)/mean
			var y=380.0+(v.rise-level)*rate
			if y< -max_height*.5 or y>800+max_height*.5:continue
			var scale: float = size*(.95+.10*v._rand(k+3))
			var width=(306 if wisp else 342)*scale
			var height=(41 if wisp else 156)*scale*(.68+.37*v._rand(k+6))
			if x< -72-width*.5 or x>1352+width*.5 or y< -height*.5 or y>800+height*.5:continue
			var a=alpha*(1.0-smoothstep(band.z,band.w,level))*(.73+.27*v._rand(k+4))
			if band.y>0:a*=smoothstep(band.x,band.y,level)
			if a<.002:continue
			var pick=v._rand(k+7)
			var shape="cloud" if pick<.5 else "tuft"
			if wisp:
				shape="cirrus" if pick<.72 else "feather"
			elif pick>.83:
				shape="tower" if pick>.94 else "bank"
			v._blit(shape,x-width*.5,y-height*.5,width,height,Color(tint,a))

func _stars(v,a):
	for i in range(48,dots.size()):
		var p=dots[i]
		var depth=.0015+.014*p.z*p.z
		var x=fposmod(p.x*1488-v.travel*depth,1488)-104
		var y=fposmod(p.y*860+v.rise*depth,860)-30
		var intensity=(.43+.46*p.z+.089*sin(v.clock*1.7+i))*a
		if p.z>.935:
			var r=4+3*sin(i)
			v._blit("spark",x-r,y-r*1.27,r*2,r*2.54,Color(1,1,1,intensity))
		else:
			var tint=Color("#ffe9b7") if i%7==0 else ICE
			var d=1.75+2.8*p.z
			v._blit("star_dot",x,y,d,d,Color(tint,intensity))

# The ground is drawn as a moving strip bent around a distant centre. The
# atmosphere, water, coast and cloud cover share an exact horizon.
func _earth(v,h):
	var opacity=smoothstep(.56,.87,h)
	var lift=smoothstep(.56,1.08,h)
	var beyond=1.0-exp(-maxf(0.0,h-1.08)/1.8)
	var radius=lerpf(8350,1610,lift)-625*beyond
	var top=645-135*lift+116*beyond
	var center=Vector2(640,top+radius)
	var sea=Color("#173985").lerp(Color("#102464"),beyond)
	# The bottom edge extends below the viewport, including the sides.
	var surface=PackedVector2Array()
	var colors=PackedColorArray()
	for x in range(-85,1375,15):
		surface.append(Vector2(x,center.y-sqrt(radius*radius-pow(x-640,2))))
		colors.append(Color(Color("#42d3f6"),opacity))
	for x in [1360,-85]:
		surface.append(Vector2(x,950))
		colors.append(Color(sea,opacity))
	v.draw_polygon(surface,colors)
	# Curve land and swirling weather in separate parallax layers.
	_belt(v,center,radius,"coast",v.travel*.023,opacity,1.0)
	_belt(v,center,radius,"weather",v.travel*.034,opacity*.93,.86)
	_halo(v,center,radius,opacity)
	v.draw_arc(center,radius,PI*1.5-.85,PI*1.5+.85,90,Color(Color.WHITE,opacity),3.0,true)

# Oddzielna siatka poświaty obejmuje obie strony łuku horyzontu.
func _halo(v,center,radius,opacity):
	var vertices=PackedVector2Array()
	var colors=PackedColorArray()
	var heights=[-40,-15,0,9,38,77,137]
	var intensity=[0,.36,.95,.53,.27,.12,0]
	var n=heights.size()
	var spread=asin(minf(.95,738.0/(radius-40)))
	for i in 49:
		var normal=Vector2.from_angle(lerpf(-spread,spread,i/48.0)-PI*.5)
		for j in n:
			vertices.append(center+normal*(radius+heights[j]))
			colors.append(Color(ICE.lerp(Color("#318dee"),smoothstep(0,70,heights[j])),opacity*intensity[j]))
	RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),glow_faces,vertices,colors)

func _belt(v,center,radius,key,offset,a,scale):
	# A pair of adjacent texture tiles; angles are continuous at the seam.
	var span=1660.0*scale
	var x=-fposmod(offset,span)-span
	var deep=465.0
	while x<1050:
		if x+span> -1050:
			var vertices=PackedVector2Array()
			for i in 57:
				var u=i/56.0
				var normal=Vector2.from_angle((x+span*u)/radius-PI*.5)
				vertices.append(center+normal*(radius-2))
				vertices.append(center+normal*(radius-deep))
			RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),belt_faces,vertices,PackedColorArray([Color(1,1,1,a)]),belt_uv,PackedInt32Array(),PackedFloat32Array(),v.art[key].get_rid())
		x+=span

func _orbit(v,h):
	var a=smoothstep(.78,.995,h)
	var x=1070-143*atan(v.travel/123000.0)
	var y=114+143*smoothstep(.78,1.93,h)
	var r=62+24*smoothstep(.83,1.37,h)
	# W głębi orbity wschodzi druga planeta. Przesuwa się znacznie
	# wolniej od satelity i znajduje się wysoko nad horyzontem.
	var distant=smoothstep(.86,1.22,h)
	if distant>.002:
		var gx=217.-84.*atan(v.travel/190000.)
		var gy=145.+74.*smoothstep(.88,1.91,h)
		v._blit("sky_glow",gx-139,gy-139,278,278,Color(1,.52,.78,.28*distant))
		v._blit("gas_giant",gx-98,gy-58,196,116,Color(1,1,1,.91*distant))
	v._blit("sky_glow",x-2*r,y-2*r,4*r,4*r,Color(.81,.87,1,.28*a))
	v._blit("moon",x-r,y-r,2*r,2*r,Color(1,1,1,a))
	if h>=1.0:
		var sx=fposmod(2550-v.travel*.123,3090)-150
		var sy=fposmod((v.rise-_lift(v,SPACE))*.123,1060)-130
		v._move_canvas(sx,sy,-.49+.12*sin(v.clock*1.7),.76)
		v._blit("satellite",-120,-60,240,120,Color(1,1,1,.92))
		v._reset()

# Linie pędu są wydłużonymi punktami w przestrzeni, bez losowania co klatkę.
# Świat przesuwa się przeciwnie do lotu. Smuga znika za jasną krawędzią.
func rush(v):
	var f=v.f
	var speed=Vector2(f.vx,f.vy).length()
	var power=smoothstep(14,100,speed)
	var boost=v.throttle
	var load_factor=smoothstep(.01,.085,absf(v.camera.wing_lag))
	var visibility=clampf(.50*smoothstep(4,23,speed)+.28*power+.14*boost+.18*load_factor,0,1)
	var streaks=smoothstep(5,32,speed)*(.56+.36*power)+.14*boost
	# Ślad cząstek jest równoległy do ich rzeczywistej drogi na ekranie.
	# Na szczycie łuku kamera może jeszcze podążać w górę.
	if trail.is_empty() or v.clock-trail[-1].z>.12:
		var yscale=(World.elevation(f.y+.05)-World.elevation(f.y))/.05
		flow_dir=Vector2(f.vx*World.TRACK_PIXELS,-f.vy*yscale).normalized()
	elif v.clock>trail[-1].z:
		var step=Vector2(v.travel-last_travel,last_rise-v.rise)
		if step.length_squared()>.0001:flow_dir=step.normalized()
	last_travel=v.travel
	last_rise=v.rise
	if v.motion and f.act==2:_airborne(v,flow_dir,speed)
	if streaks>.01 and speed>1.0:
		var tint=v.WHITE.lerp(ICE,smoothstep(.37,.95,f.y/SPACE))
		_streaks(v,flow_dir,tint,streaks,power,speed)
	_trail(v,visibility,power)

# Wysoko nad plażą i oceanem znikają najbliższe punkty odniesienia.
# Drobinki są zakotwiczone w powietrzu. Przy nawrocie mijamy je ponownie.
# Na dużej prędkości ustępują miejsca dłuższym smugom.
func _airborne(v,dir,speed):
	var h=v.f.y
	var air=smoothstep(3.,16.,speed)*(1.-smoothstep(43.,89.,speed))
	var amount=air*(.40+.60*smoothstep(5.,23.,h))*(1.-smoothstep(720.,1450.,h))
	if amount<.02:return
	var snow=v.region.polar
	var color=Color("#ffdd86").lerp(Color("#dbfcff"),v.region.sea).lerp(ICE,snow)
	var cutoff=v.actor
	for i in range(66,104):
		var p=dots[i]
		var depth=.38+.38*p.z
		var x=fposmod(p.x*1568.-v.travel*depth,1568.)-144.
		var y=fposmod(p.y*960.+v.rise*depth,960.)-80.
		if x< -88 or x>1368 or y<16 or y>792:continue
		var q=Vector2(x,y)
		var a=amount*smoothstep(157.,291.,q.distance_to(cutoff))*smoothstep(36.,120.,y)
		a*=.38+.43*p.z
		if a<.04:continue
		var r=1.+1.9*p.z
		var smear=dir*minf(20.,speed*.42*depth)
		v.draw_line(q,q+smear,Color(color,.64*a),r*1.37,true)
		if snow>.35 and i%3==0:
			v._line(x,y-r*1.7,x,y+r*1.7,Color(ICE,a*snow),r*.78)
			v._line(x-1.6*r,y,x+1.6*r,y,Color(ICE,a*snow),r*.78)

func _streaks(v,dir,tint,streaks,power,speed):
	# Jeden bufor dla całego ekranu. Wyższe prędkości wydłużają
	# odcinek rozmycia, aby ruch był płynny również w 30 kl./s.
	var length=14+(.86*minf(speed,180))*(.74+.26*power)+17*v.throttle
	var used = 0
	for i in STREAK_COUNT:
		var p=dots[i]
		var depth=.34+p.z*.53
		var x=fposmod(1680*p.x-v.travel*depth,1680)-200
		var y=fposmod(1200*p.y+v.rise*depth,1200)-200
		var head=Vector2(x,y)
		var tail=head+dir*length*(.50+.67*p.z)
		var d=Geometry2D.get_closest_point_to_segment(v.actor,head,tail).distance_to(v.actor)
		var alpha=streaks*(.30+.43*p.z)*smoothstep(142,315,d)
		alpha*=smoothstep(100,256,head.distance_to(Vector2(116,83)))
		if alpha<.012:continue
		var n=dir.orthogonal()*(1.35+1.07*p.z)
		var bright=Color(tint,alpha)
		var clear=Color(tint,0)
		streak_points[used] = head-n
		streak_points[used+1] = head
		streak_points[used+2] = head+n
		streak_points[used+3] = tail-n*.35
		streak_points[used+4] = tail
		streak_points[used+5] = tail+n*.35
		for j in 6:
			streak_colors[used+j] = bright if j == 1 else clear
		used += 6
	if used > 0:
		# Sześć wierzchołków i dwanaście indeksów na smugę.
		var indices = streak_faces.slice(0,used*2)
		RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),indices,streak_points,streak_colors)

func _trail(v,amount,power):
	# Zapamiętujemy położenia końca skrzydła i ogona z chwili przelotu.
	# Zakręt nie obraca wstecz całej smugi. Nie ma połączeń po cięciu kamery.
	var f=v.f
	var px=World.track_m(f.x,v.dist_scale)
	# Zapisujemy rzeczywisty środek postaci, również podczas wyjścia
	# z rampy i łagodnego obniżenia o 12 px przy powierzchni wody.
	var pilot_height = v.ground - v.actor.y
	var age_limit=lerpf(.37,.14,power)
	if not trail.is_empty() and v.clock-trail[-1].z>.12:
		trail.clear()
		outlets.clear()
	while not trail.is_empty() and v.clock-trail[0].z>age_limit:
		trail.pop_front()
		outlets.pop_front()
	if trail.is_empty() or v.clock>trail[-1].z:
		var wing=Vector2(-106,-107).rotated(-f.angle+v.camera.wing_lag)*v.zoom*v.camera.deployment
		var tail=Vector2(-79,13).rotated(-f.angle)*v.zoom
		outlets.append(Vector4(wing.x,wing.y,tail.x,tail.y))
		trail.append(Vector3(px, pilot_height, v.clock))
	if amount<.01 or trail.size()<3:return
	var high=PackedVector2Array()
	var low=PackedVector2Array()
	var colors=PackedColorArray()
	for i in range(trail.size()-1,-1,-1):
		var p=trail[i]
		var point = Vector2(World.screen_x(p.x, px, v.actor.x, World.TRACK_PIXELS), v.ground - p.y)
		var anchors=outlets[i]
		var tip=point+Vector2(anchors.x,anchors.y)
		if not high.is_empty() and high[-1].distance_squared_to(tip)<.25:continue
		high.append(tip)
		low.append(point+Vector2(anchors.z,anchors.w))
		var q=1.0-(v.clock-p.z)/age_limit
		colors.append(Color(ICE,amount*q*q*.92))
	if high.size()<3:return
	v.draw_polyline_colors(high,colors,2.1+power*.92,true)
	v.draw_polyline_colors(low,colors,1.4+power*.68,true)

func water_view(v):
	if not v.f.get("submerged",false):return
	var line=v.ground-12
	var depth=maxf(0.0,-v.f.y)
	var tint=Color("#4193ac").lerp(Color("#246385"),smoothstep(0,12,depth))
	v._grad(line,174,Color(tint,.39),Color("#163d67bf"))
	for i in range(20):
		var seed_point=dots[i]
		var phase=fposmod(v.clock*(.68+seed_point.y)+seed_point.x,1.0)
		var x=v.actor.x+(seed_point.z-.5)*223-53*phase+sin(phase*6+i)*7
		var y=lerpf(v.actor.y+26,line,phase)
		if y>line:
			v._dot(x,y,1.3+seed_point.y*4.4,Color(1,1,1,.12),Color(1,1,1,.71),1.2)
	for i in range(11):
		var x=v.actor.x+(i-5)*22
		var y=line+sin(v.clock*8+i*1.93)*3
		v._oval(x,y,18,3+cos(v.clock*11+i),Color(.82,.99,1,.8))
