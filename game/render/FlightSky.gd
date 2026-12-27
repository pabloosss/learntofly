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
	var night=v.polar*(1.0-smoothstep(.08,.51,altitude))
	# Każdy punkt trasy ma stałe światło. Po zawróceniu zmierzch nad
	# piaskiem i chłodniejsze światło nad lasem wracają w tych samych miejscach.
	var m=World.track_m(v.f.x,v.dist_scale)
	var grove=smoothstep(460,1050,m)*(1.0-smoothstep(1390,1870,m))
	var amber=v.desert*(1.0-v.oasis*.64)
	var high=Color("#2a87c2").lerp(Color("#4576b2"),grove)
	var mid=Color("#8bdbef").lerp(Color("#74c4cf"),grove)
	var low=Color("#ffead0").lerp(Color("#f4e3bf"),grove)
	high=high.lerp(Color("#157dc0"),v.sea).lerp(Color("#9e749e"),amber)
	mid=mid.lerp(Color("#76e1ed"),v.sea).lerp(Color("#ffb27b"),amber)
	low=low.lerp(Color("#ecfff3"),v.sea).lerp(Color("#ffdf92"),amber)
	high=high.lerp(Color("#166db6"),clear).lerp(Color("#173880"),upper)
	mid=mid.lerp(Color("#75c6e8"),clear).lerp(Color("#357fc1"),upper)
	low=low.lerp(Color("#d7eff8"),clear).lerp(Color("#a9e3f1"),upper)
	high=high.lerp(Color("#111c44"),night).lerp(Color("#251d57"),twilight).lerp(Color("#080b26"),orbit)
	mid=mid.lerp(Color("#24537e"),night).lerp(Color("#3a448a"),twilight).lerp(Color("#191c52"),orbit)
	low=low.lerp(Color("#88b8c2"),night).lerp(Color("#489dd5"),twilight).lerp(Color("#203277"),orbit)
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
	var flock=1.0-smoothstep(.35,.8,v.polar)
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
	var amber=v.desert*(1.0-v.oasis*.64)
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
			var u=(i+v.travel*.025)*.006+v.clock*.45+layer*.4
			var y=base+52*sin(u*.58)+31*cos(u*1.6)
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
	var tower_tint=Color.WHITE.lerp(Color("#ffc68e"),.97*v.desert).lerp(Color("#6080b1"),night)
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
	var clarity=(.84+.13*smoothstep(0,2300,v.rise))*(1.0-.88*v.sea)
	var color=Color.WHITE.lerp(Color("#ffad8b"),v.desert*.91).lerp(Color("#5472ad"),night)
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
	var ridge=Color("#4f9e9d").lerp(Color("#cb8279"),v.desert)
	ridge=ridge.lerp(Color("#73b0c1"),v.sea).lerp(Color("#638fb1"),v.polar)
	var relief=1.0-.76*v.sea+.64*v.polar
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
func _cloud_layer(v,band,flow,space_x,space_y,start,sizes,alpha,seed_id,wisp=false):
	if alpha<=.005:return
	var max_height=(41 if wisp else 156)*sizes.y*1.11
	if v.rise>band.w+(420.0+max_height*.5)/flow.x:return
	if band.y>0 and v.rise<band.x-(380.0+max_height*.5)/flow.x:return
	# Zakres rzędów w układzie świata. Odległy rząd (flow.x) obejmuje
	# największy obszar. Margines uwzględnia rozrzut i rozmiar ilustracji.
	var mean=(flow.x+flow.y)*.5
	var mid=380.0-start-v.rise*mean
	var pad=space_y*.24+(420.0+max_height*.5)*mean/flow.x
	var tint=Color.WHITE.lerp(Color("#ffbb8c"),.91*v.desert).lerp(Color("#8ec4ef"),v.polar*.71)
	for row in range(ceili((mid-pad)/space_y),floori((mid+pad)/space_y)+1):
		var depth=v._rand(row*131+seed_id+7907)
		var rate=lerpf(flow.x,flow.y,depth)
		var size=lerpf(sizes.x,sizes.y,depth)
		var spacing=space_x*rate/mean
		var margin=(153 if wisp else 171)*size*1.05+2
		var ox=v.travel*rate-spacing*v._rand(row+seed_id)
		for col in range(ceili((ox-72-margin)/spacing-.35),floori((1352+ox+margin)/spacing)+1):
			var k=seed_id+row*7907+col*13
			var x=(col+.35*v._rand(k+5))*spacing-ox
			var jitter=(v._rand(k+1)-.5)*space_y*(.48 if wisp else .34)
			var level=(380.0-start-row*space_y-jitter)/mean
			var y=380.0+(v.rise-level)*rate
			if y< -max_height*.5 or y>800+max_height*.5:continue
			var scale=size*(.95+.10*v._rand(k+3))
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
	if streaks>.01 and speed>1.0:
		var tint=v.WHITE.lerp(ICE,smoothstep(.37,.95,f.y/SPACE))
		_streaks(v,flow_dir,tint,streaks,power,speed)
	_trail(v,visibility,power)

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
	var elevation=World.elevation(f.y)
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
		trail.append(Vector3(px,elevation,v.clock))
	if amount<.01 or trail.size()<3:return
	var high=PackedVector2Array()
	var low=PackedVector2Array()
	var colors=PackedColorArray()
	for i in range(trail.size()-1,-1,-1):
		var p=trail[i]
		var point=v.actor+Vector2((p.x-px)*World.TRACK_PIXELS,elevation-p.y)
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

func prepare(v):
	v._svg("sun_disk",200,200,"""
	<defs><linearGradient id="disk" x1="0%" y1="0%" x2="0%" y2="100%">
	<stop offset="0" stop-color="#fffdeb"/><stop offset=".54" stop-color="#fffad3"/>
	<stop offset="1" stop-color="#ffdc78"/></linearGradient></defs>
	<g stroke="none"><circle cx="100" cy="100" r="68" fill="#fff1a7" fill-opacity=".12"/>
	<circle cx="100" cy="100" r="57" fill="#ffe291" fill-opacity=".28"/>
	<circle cx="100" cy="100" r="49" fill="url(#disk)" stroke="#fffdee" stroke-width="2.5"/>
	<path d="M66 79Q78 50 114 60Q86 59 66 79ZM90 135L135 130L130 133ZM120 126L141 122L138 125Z" fill="#fffdf3"/>
	<path d="M42 110C34 80 59 45 87 43Q38 58 42 110ZM117 159Q154 149 161 108Q154 145 117 159Z" fill="#ffefb6" opacity=".8"/>
	<path d="M40 107L119 105L96 109L141 111L52 114ZM91 116L158 112L142 117L169 118L134 120Z" fill="#fffbd8" opacity=".61"/>
	</g>""",1.3)
	v._svg("sky_glow",300,300,"""
	<defs><radialGradient id="glow"><stop offset="0" stop-color="#fffcdc"/>
	<stop offset=".35" stop-color="#fffcdc" stop-opacity=".54"/>
	<stop offset="1" stop-color="#fffcdc" stop-opacity="0"/></radialGradient></defs>
	<circle cx="150" cy="150" r="150" fill="url(#glow)" stroke="none"/>""",1.0)
	v._svg("sky_rays",460,325,"""
	<defs><linearGradient id="beam" x1="1" y1="0" x2=".6" y2="1">
	<stop offset="0" stop-color="#fffceb"/><stop offset="1" stop-color="#fffceb" stop-opacity="0"/></linearGradient></defs>
	<path d="M410 3L0 113L16 146L410 7ZM410 4L24 232L31 237L410 8ZM410 7L53 235L63 267L416 10ZM411 11L121 304L192 320L417 11ZM413 12L235 314L242 319L416 13ZM414 11L246 315L280 325L420 15ZM417 13L302 321L326 317L420 11ZM421 14L370 313L395 317L424 10ZM423 10L456 287L458 253Z" fill="url(#beam)" stroke="none"/>""",1.0)
	v._svg("nebula",1000,300,"""
	<defs><radialGradient id="veil"><stop stop-color="#a88bef" stop-opacity=".68" offset="0"/>
	<stop offset="1" stop-color="#745bf0" stop-opacity="0"/></radialGradient>
	<radialGradient id="mist"><stop stop-color="#5ab0f5" stop-opacity=".47" offset="0"/>
	<stop offset="1" stop-color="#4682de" stop-opacity="0"/></radialGradient></defs>
	<g stroke="none" fill="url(#veil)"><ellipse cx="512" cy="144" rx="480" ry="80"/>
	<ellipse cx="381" cy="175" rx="151" ry="86"/><ellipse cx="665" cy="101" rx="200" ry="77"/></g>
	<path d="M120 189C301 157 314 199 512 144C547 125 715 116 826 116Q677 73 430 153C282 201 262 132 120 189ZM290 210Q344 227 476 177Q373 220 290 210ZM489 92Q569 48 785 72Q602 69 489 92Z" fill="url(#veil)" stroke="none" opacity=".34"/>
	<path d="M239 182Q387 119 452 127Q502 58 721 64Q386 72 239 182ZM398 186Q494 176 561 141L506 170Q602 140 740 144Q588 134 398 186Z" fill="#8bd0f8" stroke="none" opacity=".1"/>
	<g stroke="none" fill="url(#mist)"><ellipse cx="525" cy="100" rx="219" ry="88"/>
	<ellipse cx="622" cy="192" rx="233" ry="91"/><ellipse cx="203" cy="125" rx="182" ry="83"/></g>""",1.0)
	# Daleki, zaśnieżony łańcuch gór i bliższa warstwa skał mają
	# różne długości panoramy. Na styku kafli zgadza się profil i kolor.
	var rock="""
	<defs><linearGradient id="stone" x1="0%" y1="0%" x2="0%" y2="100%">
	<stop offset="0" stop-color="#5579ad"/><stop offset=".61" stop-color="#7197b8"/>
	<stop offset="1" stop-color="#91bdc9"/></linearGradient>
	<linearGradient id="snow" x1="0%" y1="0%" x2="0%" y2="100%">
	<stop offset="0" stop-color="#fffae5"/><stop offset=".55" stop-color="#ddf3f5"/>
	<stop offset="1" stop-color="#adcfe1"/></linearGradient></defs>"""
	v._svg("alps",1250,277,rock+"""
	<g stroke="none">
	<path d="M0 166L27 142L57 144L97 96L142 84L219 15L238 49L271 57L305 93L353 107L382 82L438 137L454 129L482 148L534 132L550 105L583 91L611 42L634 46L684 112L729 94L754 107L790 81L837 83L876 56L901 71L930 42L949 52L1000 9L1051 74L1095 88L1123 122L1135 120L1161 142L1195 102L1250 166V277H0Z" fill="url(#stone)"/>
	<path d="M44 195L114 133L145 87L217 16L191 81L199 102L236 69L214 136L171 171L208 162L145 202ZM273 159L373 92L352 154L307 174ZM398 196L457 131L449 167ZM479 207L554 125L545 154L593 96L609 50L626 48L644 83L613 70L598 147L666 121L641 163L587 160L528 202ZM717 159L766 118L791 86L771 140L837 86L874 59L866 104L851 111L843 138L809 132ZM838 175L913 127L949 79L999 10L993 81L972 133L1007 110L1031 117L969 149L930 155L871 212ZM1135 184L1195 103L1183 154L1220 166Z" fill="#9fc6d7"/>
	<path d="M86 147L141 85L219 15L238 49L271 57L305 93L289 85L274 89L248 64L244 81L219 48L192 83L199 57L164 98L153 95L121 124L121 117ZM337 134L382 82L413 112L390 101L384 116L376 96ZM539 125L583 91L611 42L634 46L673 99L631 72L624 58L615 84L602 71L579 112L572 103ZM772 95L790 81L837 83L876 56L901 71L930 42L949 52L1000 9L1051 74L1095 88L1070 91L1031 64L1035 80L998 37L986 53L995 68L978 56L947 88L951 62L921 79L931 59L901 96L887 85L883 105L872 75L849 98L843 89L821 116L813 93ZM1160 144L1195 102L1216 127L1197 118L1189 132L1186 122Z" fill="url(#snow)"/>
	<path d="M219 15L238 49L271 57L305 93L276 74L273 67L240 60ZM612 43L633 46L672 98L632 61ZM1000 9L1051 74L1095 88L1048 82L1019 56Z" fill="#ffefc2"/>
	<path d="M231 49L262 63L284 95L267 86L294 125L278 111L259 105ZM634 70L673 99L688 130L657 110L659 126ZM1020 61L1054 83L1077 109L1059 97L1090 138L1051 115Z" fill="#f3d9ae" opacity=".8"/>
	<path d="M63 150L133 140L205 143L188 147ZM407 135L584 130L521 136ZM882 126L980 118L1062 126L993 129Z" fill="#d2e7ec" opacity=".82"/>
	<path d="M0 199L53 177L121 200L246 143L296 137L437 206L529 190L632 128L692 147L774 133L901 193L963 153L1053 151L1162 207L1250 199V277H0Z" fill="#91bdc9"/>
	</g>""",.92)
	v._svg("spurs",1370,277,rock+"""
	<g stroke="none">
	<path d="M0 214L53 147L88 144L112 110L191 53L232 96L250 91L289 113L327 111L398 178L463 159L501 177L573 130L609 123L681 55L712 67L753 49L792 89L814 88L835 112L887 151L910 148L942 171L1002 128L1045 133L1099 78L1151 32L1166 57L1194 70L1234 129L1260 141L1306 120L1332 164L1370 214V277H0Z" fill="url(#stone)"/>
	<path d="M12 218L111 112L191 53L162 120L191 115L127 174ZM149 209L224 139L232 96L250 91L269 118L228 159ZM276 163L327 111L319 164L305 147ZM432 208L463 159L501 177L530 158L478 209ZM538 208L609 123L681 55L652 129L667 117L624 182ZM658 177L712 67L753 49L727 122L759 104L713 164ZM823 163L814 88L835 112L887 151L847 139ZM951 229L1002 128L1045 133L1019 147L1043 157ZM1012 201L1099 78L1151 32L1131 108L1152 97L1092 176ZM1241 216L1306 120L1296 176Z" fill="#a2c6cb"/>
	<path d="M106 119L191 53L232 96L202 81L201 96L188 79L178 100L169 92L149 116L157 96ZM578 145L681 55L712 67L753 49L792 89L767 81L750 63L745 83L727 77L701 104L713 78L676 70L658 104L660 87L636 112L644 95ZM1072 116L1099 78L1151 32L1166 57L1194 70L1219 110L1184 83L1175 86L1150 62L1141 81L1133 71L1119 95L1121 76Z" fill="url(#snow)"/>
	<path d="M191 53L231 96L249 91L289 114L258 105L279 131L253 116L243 128L220 97L208 107ZM681 55L712 67L753 49L792 89L774 87L795 116L755 79L749 90L741 64L700 93ZM1151 32L1166 57L1194 70L1234 129L1205 104L1206 116L1175 86L1174 99L1158 64Z" fill="#fff3cd"/>
	<path d="M207 109L192 149L205 143L169 175ZM285 120L321 142L364 152L309 150ZM665 133L692 96L673 154L682 148L657 169ZM777 112L818 137L786 129L803 161ZM1147 78L1152 138L1168 129L1185 158L1172 120L1161 123Z" fill="#c7dce5" opacity=".8"/>
	<path d="M41 168L178 152L208 155L307 146L273 155L422 162L275 167L297 175L162 163ZM720 117L781 111L873 119L790 117ZM492 172L550 163L721 158L624 170L681 172L553 175ZM963 149L1065 140L1228 142L1161 152L1172 157L1037 147Z" fill="#f2f9f0" opacity=".57"/>
	<path d="M0 229L78 189L206 172L237 164L302 169L414 218L507 191L588 196L689 145L753 142L807 179L918 210L1155 131L1200 184L1244 180L1370 229V277H0Z" fill="#91bdc9"/>
	</g>""",1.0)
	v._svg("cloudbank",1024,230,"""
	<defs><linearGradient id="cotton" x1="0%" y1="0%" x2="0%" y2="100%">
	<stop offset="0" stop-color="#ffefd1"/><stop offset=".17" stop-color="#fffdf3"/>
	<stop offset=".38" stop-color="#e7f2fe"/><stop offset="1" stop-color="#b3d2ee"/></linearGradient></defs>
	<g stroke="none">
	<path d="M0 77Q32 86 55 65Q61 32 114 47C135 4 204 4 211 55Q257 47 263 76Q302 47 333 74Q335 37 390 54Q457 10 501 48Q534 29 557 66Q609 55 642 90Q662 60 704 67Q732 20 790 42Q822 4 872 15Q920 25 927 62Q969 38 994 66Q1000 74 1024 77V230H0Z" fill="url(#cotton)"/>
	<path d="M0 111Q56 123 103 83Q176 93 204 56Q214 109 268 88Q337 123 381 66Q437 72 493 48Q541 110 610 92Q691 125 725 81Q790 91 821 43Q858 85 929 69Q985 111 1024 111V230H0Z" fill="#c7e1fa"/>
	<path d="M0 137Q39 128 58 141Q98 99 161 123Q192 106 258 145Q314 104 351 132Q394 83 464 115Q522 84 571 126Q623 112 657 157Q683 127 740 144Q773 98 844 121Q915 90 960 135Q978 127 1024 137V230H0Z" fill="#fffbec"/>
	<path d="M0 199Q46 203 89 163Q125 179 170 142Q234 181 275 166Q313 183 369 149Q420 164 464 130Q490 149 515 139Q581 184 624 159Q669 198 752 170Q812 183 847 140Q888 159 927 141Q961 193 1024 199V230H0Z" fill="#c1d9ec"/>
	<path d="M74 76Q93 46 109 81Q116 40 158 52Q134 41 112 57Q94 45 74 76ZM390 68Q430 22 482 47Q451 31 411 74Q406 61 390 68ZM809 65Q848 8 899 35Q874 34 849 55Q834 42 809 65ZM260 172L381 166L347 172ZM604 181L664 172L819 172L721 182Z" fill="#fffdf5"/>
	<path d="M30 108L103 96L224 105L171 109L177 111ZM361 93L430 82L534 91L499 96ZM817 113L936 99L993 103L958 109Z" fill="#9bbce5" opacity=".56"/>
	</g>""",1.0)
	v._svg("airship",297,133,"""
	<path d="M18 53L3 6L53 11L81 48L42 106L5 110Z" fill="#b75843" stroke="#674338"/>
	<path d="M100 89L120 119H175L196 92M94 118H112" stroke="#563c37" stroke-width="4" fill="#955139"/>
	<path d="M39 59C54 -10 236 -20 291 52C274 108 70 130 39 59Z" fill="#ffdda0" stroke="#654537" stroke-width="3"/>
	<path d="M42 54C85 14 219 -1 287 52C225 26 98 41 40 61ZM46 69C95 87 233 83 286 60C251 103 89 127 46 69Z" fill="#d46647" stroke="none"/>
	<path d="M66 51Q147 16 213 25M122 114H168" stroke="#fff1d2" stroke-width="4"/>
	<path d="M4 61L82 57L57 69H10Z" fill="#f2bc63" stroke="#794936"/>
	<path d="M93 106V129" stroke="#523832" stroke-width="4"/>""")
	v._svg("airliner",446,73,"""
	<defs><linearGradient id="trail"><stop offset="0" stop-color="#fff" stop-opacity="0"/>
	<stop offset="1" stop-color="#fff" stop-opacity=".86"/></linearGradient></defs>
	<path d="M1 22L362 32V35L0 34ZM13 40L357 41V43L10 54Z" stroke="none" fill="url(#trail)"/>
	<path d="M323 35L308 10H326L344 28H374L356 7H369L393 28H422Q439 30 444 37Q442 45 423 45H350Z" fill="#fffdf1" stroke="#497b9f" stroke-width="1.5"/>
	<path d="M323 36L308 10H326L344 28ZM354 44L422 43L442 39L411 46Z" fill="#e86848" stroke="none"/>
	<path d="M398 38L363 68H347L369 38" fill="#c3e3ed" stroke="#497b9f" stroke-width="1.5"/>
	<path d="M414 34H434M405 35H402M393 35H390M381 35H378M369 35H366" stroke="#3a6a87" stroke-width="3"/>""")
	v._svg("probe",125,246,"""
	<path d="M62 149L62 211M47 167L62 196L80 167" stroke="#bce3f6" stroke-width="2"/>
	<path d="M6 80C6 -19 117 -19 118 80Q118 137 62 175Q6 137 6 80Z" fill="#f6f7ee" stroke="#5880a0"/>
	<path d="M9 96Q90 148 111 43Q138 116 62 175Q14 137 9 96" fill="#b7d5e5" stroke="none"/>
	<path d="M23 70Q32 27 61 24" stroke="white" stroke-width="8"/>
	<path d="M48 211H76V234H48ZM77 213L96 198M47 216L29 189" fill="#e5a041" stroke="#435871"/>
	<rect x="57" y="214" width="12" height="9" fill="#5996b6"/>""")
	v._svg("balloon",116,180,"""
	<path d="M37 118L50 158M76 118L66 159" stroke="#584841" stroke-width="3"/>
	<path d="M5 56Q6 6 57 4Q109 4 111 54Q115 96 68 135H46Q3 98 5 56Z" fill="#c85a41" stroke="#803e37" stroke-width="3"/>
	<path d="M57 5Q-4 40 51 134H47Q-34 34 57 5Q139 24 68 134H64Q114 31 57 5Z" fill="#ffdb92" stroke="none"/>
	<path d="M56 5Q33 41 55 134H61Q76 40 56 5Z" fill="#ffefbb" stroke="none"/>
	<path d="M8 78Q61 105 109 73Q101 103 68 135H46Q16 108 8 78Z" fill="#96413c" opacity=".29" stroke="none"/>
	<path d="M44 152H71L68 171H47Z" fill="#c29151" stroke="#694039" stroke-width="3"/>
	""")
	v._svg("crescent",88,88,"""
	<g stroke="none"><circle cx="44" cy="44" r="41" fill="#4a80a8" fill-opacity=".29"/>
	<path d="M56 3A43 43 0 1 0 85 57A39 39 0 0 1 56 3Z" fill="#fffdee"/>
	<g fill="#bee1ea"><circle cx="19" cy="39" r="6"/><circle cx="26" cy="60" r="9"/><circle cx="49" cy="73" r="5"/><circle cx="62" cy="64" r="3"/></g>
	</g>""")
	# Cumulus, jego podświetlone krawędzie i zimne podbrzusze są
	# jedną teksturą. W trakcie ruchu nie trzeba przeliczać geometrii.
	var sunlight="""
	<defs><linearGradient id="edge" x1="0%" y1="100%" x2="75%" y2="0%">
	<stop offset="0" stop-color="#d5f1fb"/><stop offset=".46" stop-color="#fff7db"/>
	<stop offset=".78" stop-color="#fffff8"/><stop offset="1" stop-color="#ffecbc"/></linearGradient>
	<linearGradient id="puff" x1="20%" y1="96%" x2="74%" y2="5%">
	<stop offset="0" stop-color="#aed0e3"/><stop offset=".42" stop-color="#dfecfa"/>
	<stop offset="1" stop-color="#fff5df"/></linearGradient>
	<linearGradient id="shade" x1="0%" y1="0%" x2="0%" y2="100%">
	<stop offset="0" stop-color="#95badd"/><stop offset="1" stop-color="#c6dcec"/></linearGradient></defs>"""
	v._svg("cloud",342,156,sunlight+"""
	<g stroke="none">
	<path d="M8 116Q22 103 51 108Q51 76 81 85Q84 47 127 61Q130 24 164 30C189 -6 241 10 238 50Q270 42 277 83Q297 80 302 101L337 113L286 118Q245 144 202 128Q129 144 104 127L40 125L78 119Z" fill="url(#edge)"/>
	<path d="M13 115L53 110Q54 93 76 91Q78 110 107 93Q128 95 120 77C113 50 177 24 174 75Q191 59 210 81Q206 61 227 57Q215 90 256 84Q255 68 272 68L277 87Q301 85 302 103L329 113L279 118Q254 139 201 127Q130 142 104 127L40 125L78 119Z" fill="url(#puff)"/>
	<path d="M58 120L97 113Q119 90 144 113Q161 97 172 110Q210 91 227 112Q256 93 267 113L308 114L271 120Q253 135 205 125Q148 139 122 124Z" fill="url(#shade)"/>
	<path d="M158 38Q188 3 216 27Q204 21 191 31Q174 25 158 38ZM251 58Q266 56 269 77Q262 64 251 69ZM62 86Q82 83 90 105Q81 96 62 100Z" fill="#fff4d8"/>
	<path d="M25 135L92 130L130 135ZM213 139L267 132L306 134L229 138ZM249 31Q263 16 269 35Z" fill="#e1f2f8"/>
		<path d="M77 98Q90 62 114 68Q97 73 97 88Q88 83 77 98ZM125 73Q138 36 168 41Q149 43 146 59Q140 54 125 73ZM180 58Q218 41 231 80Q217 64 207 72Q210 54 180 58Z" fill="#fff9ee"/>
	<path d="M90 122Q136 106 174 124Q142 120 135 126L113 121ZM186 95Q198 78 216 85Q189 85 194 99ZM212 116L316 111L279 116Z" fill="#f3fbff"/>
</g>""",1.48)
	v._svg("tuft",342,156,sunlight+"""
	<g stroke="none">
	<path d="M5 110L29 98Q31 75 54 74Q57 42 93 44C98 11 141 21 146 41Q177 35 191 71Q212 60 226 80Q243 55 268 88Q290 78 298 100L334 113L284 121L314 126L216 128Q188 138 150 134L84 127L12 122L60 114Z" fill="url(#edge)"/>
	<path d="M10 109L38 100Q38 77 63 81Q64 51 94 54Q107 38 116 49Q86 85 132 94Q152 74 168 86Q178 79 174 54Q201 101 214 86Q238 80 248 101Q264 84 289 99L263 105L325 113L271 119L314 125L216 128Q188 138 150 134L84 127L12 122L60 114Z" fill="url(#puff)"/>
	<path d="M38 113Q72 81 98 105Q131 85 151 107Q166 98 178 114Q200 103 225 116L291 120L224 125Q171 137 149 130L84 124L52 123L105 119Z" fill="url(#shade)"/>
	<path d="M29 66Q32 47 51 64ZM71 65Q77 39 115 56Q99 49 93 67ZM155 80Q164 101 194 104Q163 111 155 80Z" fill="#fff8e4"/>
	<path d="M38 132L135 130L101 135ZM221 135L273 130L301 135Z" fill="#dbeef6"/>
		<path d="M76 84Q80 66 103 60Q88 69 92 76Q87 71 76 84ZM110 65Q148 66 154 94Q140 69 122 90Q127 74 110 65ZM195 94Q213 64 230 90Q212 80 207 96Q203 91 195 94ZM212 121L286 115L252 122Z" fill="#fff7e2"/>
</g>""",1.48)
	v._svg("tower",560,270,sunlight+"""
	<g stroke="none">
	<path d="M3 215Q27 187 97 186Q82 139 146 152Q149 113 190 117Q158 65 212 56C201 6 288 1 286 32Q307 19 317 54Q353 53 341 94Q375 109 349 130Q388 91 424 141Q455 136 456 170Q489 162 498 196L559 210L475 218Q436 243 353 225Q265 270 150 231L27 233L101 222Z" fill="url(#edge)"/>
	<path d="M8 215L109 198Q90 165 156 168Q153 118 201 134Q226 112 202 90Q250 58 223 42C272 23 292 57 272 91Q329 50 329 116Q324 160 374 136Q375 164 400 153Q428 143 438 180Q455 174 475 206L542 209L460 219L326 227Q249 244 151 229L34 232L96 220Z" fill="url(#puff)"/>
	<path d="M74 221Q176 162 202 201Q228 131 293 165Q310 128 348 197Q387 171 411 205L487 216L319 226L174 232Z" fill="url(#shade)"/>
	<path d="M197 110Q229 97 211 72Q227 82 245 75C278 77 304 123 278 144Q290 109 259 108Q230 96 229 133Q219 113 197 110ZM280 140Q321 146 311 116Q325 145 336 145C387 114 410 156 394 170Q386 151 362 170Q336 147 310 167Q305 150 280 140ZM115 216L188 191Q188 177 216 180Q219 160 266 179L221 189L151 217Z" fill="#f3f8f2"/>
	<path d="M33 224L257 219L99 229ZM288 203L498 195L436 202ZM149 242L231 239L295 242ZM364 243L486 235L527 241Z" fill="#fffde7"/>
		<path d="M189 88Q184 64 216 60Q201 64 200 78ZM222 49Q212 9 271 28Q264 23 244 34Q227 27 222 49ZM319 91Q336 80 314 64Q322 78 309 89ZM267 179Q301 111 335 190Q311 146 287 169Q288 158 267 179Z" fill="#fff7df"/>
	<path d="M44 210Q122 206 136 208L104 214ZM254 191L360 188L291 194ZM302 230L416 227L398 233Z" fill="#ecf8ff"/>
</g>""",1.12)
	v._svg("bank",560,270,sunlight+"""
	<g stroke="none">
	<path d="M8 222L84 188Q53 157 118 137Q113 111 154 118Q145 74 192 82Q202 35 238 62Q275 47 276 98Q342 83 333 153Q359 109 398 140Q389 93 437 103Q488 87 479 145Q498 127 509 178L548 199L483 211L545 218Q414 245 362 224Q258 248 142 231Z" fill="url(#edge)"/>
	<path d="M67 214Q122 145 172 164Q138 106 198 127C182 86 230 57 254 110Q224 114 250 140Q281 121 306 160Q327 184 338 169Q359 124 401 145Q404 99 448 121Q423 163 472 161Q491 155 505 186L546 199L470 206L494 220Q433 237 351 220L201 231Z" fill="url(#puff)"/>
	<path d="M38 221L148 194Q174 140 237 193Q249 169 288 202Q389 153 402 203L475 220L315 224L219 238Z" fill="url(#shade)"/>
	<path d="M15 228L283 218L162 231ZM167 191L288 177L316 182L195 190ZM273 239L426 226L555 232Z" fill="#fffef0"/>
		<path d="M88 183Q79 146 126 145Q107 150 106 164Q90 157 88 183ZM146 127Q152 83 195 90Q170 96 167 111Q149 108 146 127ZM181 114Q212 71 238 98Q201 83 198 108Q191 103 181 114ZM273 134Q310 102 329 156Q305 124 290 145Q293 131 273 134ZM390 148Q417 102 460 133Q421 113 414 146Q416 132 390 148Z" fill="#fffae4"/>
</g>""",1.12)
	v._svg("star_dot",10,10,'<circle cx="5" cy="5" r="4" fill="white" stroke="none"/>')
	v._svg("spark",18,22,'<path d="M9 0L11 9L18 11L11 13L9 22L7 13L0 11L7 9Z" fill="#fffade" stroke="none"/>')
	v._svg("cirrus",306,41,"""
	<g stroke="none">
	<path d="M2 32Q85 17 141 17Q194 1 257 9Q193 10 179 19L286 16L245 22L305 25L158 29L167 26Q74 30 2 32Z" fill="#fffffa"/>
	<path d="M19 37L126 27L219 29L116 34ZM58 15L99 13L166 8L107 16ZM189 37L258 31L307 33Z" fill="#d2e7fb"/>
	<path d="M118 24Q142 3 217 3Q168 9 154 20ZM228 10Q253 9 281 4L261 9Z" fill="#fffdf2"/>
	</g>""",1.3)
	v._svg("feather",306,41,"""
	<g stroke="none">
	<path d="M4 23Q44 21 86 13L139 9L111 15Q175 4 216 15L256 16L233 22L303 24Q211 29 163 22L44 25Z" fill="#fffdf3"/>
	<path d="M84 33Q147 24 247 26L149 33L175 29ZM10 27L69 25L102 27ZM117 12L190 3L205 7Z" fill="#d4ecfa"/>
	</g>""",1.3)
	v._svg("coast",1660,465,"""
	<defs><linearGradient id="isles" x1="0%" y1="0%" x2="0%" y2="100%">
	<stop offset="0" stop-color="#95e5c7"/><stop offset=".35" stop-color="#66cead"/><stop offset="1" stop-color="#35759c"/></linearGradient></defs>
	<g stroke="#bfefd2" stroke-width="7" fill="url(#isles)">
	<path d="M92 37L126 16L279 4L367 15L384 32L482 23L605 47L692 82L669 98L594 92L564 135L482 140L470 161L396 167L354 209L275 195L296 229L336 225L361 291L423 325L458 440L296 457L250 376L181 348L200 272L155 258L187 209L127 159L160 114L103 116L121 102L70 85Z"/>
	<path d="M701 132L760 111L846 146L909 144L932 181L1027 246L982 308L918 327L870 387L757 429L722 322L743 294L702 244L641 233L634 196L678 163Z"/>
	<path d="M1035 31L1212 12L1283 28L1392 21L1544 56L1581 85L1497 93L1458 151L1402 138L1351 170L1293 145L1242 185L1228 130L1158 124L1118 93L1021 91L969 61Z"/>
	<path d="M1202 341L1300 281L1396 295L1430 334L1415 425L1304 396L1251 411Z"/>
	<path d="M617 109L652 112L627 132L605 131ZM1357 206L1449 179L1397 214L1320 229ZM541 272L564 285L530 311L520 282Z"/>
	</g>
	<g fill="#328a91" stroke="none">
	<path d="M122 59L318 37L299 56L380 64L426 41L489 73L562 85L465 101L384 141L294 125L234 151L190 161L221 104L149 91L193 78Z"/>
	<path d="M781 223L843 184L893 210L875 229L952 253L842 315L806 386L753 318Z"/>
	<path d="M1066 48L1255 31L1310 77L1368 39L1488 63L1388 82L1309 119L1281 93L1162 100Z"/>
	</g>
	<path d="M22 56L75 42L24 72L43 72ZM354 251L397 207L417 201L384 226ZM584 190L600 181L588 222L565 230ZM990 212L1032 244L1067 240L1044 265ZM1191 156L1216 153L1250 202ZM1502 142L1529 103L1572 111L1558 125ZM1467 239L1511 216L1550 223L1522 245Z" fill="#57d2ce" stroke="none"/>
	<path d="M177 92L220 61L256 70L288 63L317 79L278 74L237 79ZM320 128L346 96L364 107L415 90L378 122L357 114L345 119L360 145ZM733 188L752 151L767 147L787 170L794 172L775 209L790 228L759 210ZM807 209L846 180L880 210L892 208L911 257L860 215L839 228ZM1097 82L1145 55L1175 95L1155 73ZM1378 74L1402 59L1467 74L1388 82Z" fill="#acd2a9" stroke="none"/>
	<path d="M236 97L302 76L358 99L305 95L283 124ZM749 182L825 162L889 191L829 182L768 218ZM1213 50L1247 60L1321 45L1277 81Z" stroke="none" fill="#e1cf8a"/>
	""",1.0)
	v._svg("weather",1660,465,"""
	<g fill="#fcfffa" stroke="none">
	<path d="M12 53Q124 25 297 43Q195 41 184 56Q296 57 394 36Q307 83 178 74Q48 62 12 53Z"/>
	<path d="M38 165Q121 141 279 150Q308 126 411 142Q481 110 615 115Q422 144 407 174Q313 183 275 166Q187 181 38 165Z"/>
	<path d="M521 56L610 36L666 37L695 23L893 22L823 31L892 39L691 50L591 48Z"/>
	<path d="M1646 103Q1499 60 1360 87Q1262 50 1088 67Q1189 82 1282 90L1236 102Q1355 103 1383 123Q1475 120 1520 102Z"/>
	<path d="M743 185C795 99 1098 111 1089 185C1074 254 847 244 860 190Q886 152 979 175Q908 174 916 206Q975 221 1035 185Q955 107 743 185Z"/>
	<path d="M759 194Q824 250 1044 247Q826 311 759 194ZM1041 124Q1208 165 1043 227Q1103 197 1098 169Z"/>
	<path d="M1542 255Q1447 234 1388 267Q1241 268 1164 308Q1337 285 1463 301L1414 286Z"/>
	<path d="M26 364Q96 286 230 303L272 264Q382 260 555 298L461 302Q299 278 194 346Z"/>
	<path d="M74 382L293 355L201 387ZM392 203L575 180L500 207ZM580 380Q717 327 968 371L767 364L852 397Z"/>
	<path d="M21 39L131 21L290 23L185 31ZM89 102L148 85L258 89L193 95ZM311 94L492 61L419 83L342 96ZM1129 161Q1333 120 1556 149Q1262 136 1129 161ZM625 139Q746 67 931 84Q773 87 625 139ZM1247 230L1390 211L1317 224L1347 227ZM837 365Q953 324 1117 349Q979 338 837 365Z" opacity=".6"/>
	</g>""",1.0)
	v._svg("moon",180,180,"""
	<defs><linearGradient id="ivory" x1="0%" y1="0%" x2="76%" y2="100%">
	<stop offset="0" stop-color="#fcfaf0"/><stop offset=".51" stop-color="#ffe8be"/>
	<stop offset="1" stop-color="#c1c6e0"/></linearGradient></defs>
	<circle cx="90" cy="90" r="87" fill="url(#ivory)" stroke="#fff5d5" stroke-width="3"/>
	<path d="M113 6A87 87 0 1 1 20 142Q105 180 139 101Q162 39 113 6Z" fill="#8888b2" stroke="none"/>
	<g stroke="none" fill="#c6bbc1">
	<ellipse cx="46" cy="68" rx="21" ry="24"/><circle cx="93" cy="45" r="9"/>
	<circle cx="92" cy="115" r="26"/><circle cx="53" cy="111" r="6"/>
	<circle cx="129" cy="88" r="7"/><circle cx="64" cy="35" r="7"/>
	</g>
	<path d="M26 69Q30 42 57 47M68 113Q73 83 105 93M84 44Q87 34 95 36" stroke="#9cabb6" stroke-width="4"/>
	<path d="M128 145Q160 135 162 89M114 156L106 161" stroke="#868dae" stroke-width="6"/>
	""")
	v._svg("satellite",240,120,"""
	<path d="M11 68H230" stroke="#e2bb67" stroke-width="11"/>
	<path d="M4 39H87V92H4ZM154 39H237V92H154Z" fill="#486da1" stroke="#fff3c8" stroke-width="4"/>
	<path d="M5 65H86M31 39V92M58 39V92M155 65H236M181 39V92M208 39V92" stroke="#8fd0f5"/>
	<path d="M94 42Q117 26 146 42V90Q119 106 94 90Z" fill="#d9e7f2" stroke-width="3"/>
	<path d="M95 77Q116 92 144 77V90Q119 106 94 90Z" fill="#f3b550"/>
	<path d="M114 35V21L143 5M98 22Q129 69 151 20Z" fill="#e4b258" stroke-width="3"/>
	<circle cx="143" cy="6" r="5" fill="#ff5c46"/><circle cx="118" cy="59" r="10" fill="#ef614b"/>
	<path d="M115 57L121 55" stroke="white" stroke-width="4"/>
	""")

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
