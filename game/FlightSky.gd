extends RefCounted

## Each layer samples the same camera displacement in both axes.
## Motion is a function of distance travelled, never of frame count.
const SPACE = preload("res://Data.gd").SPACE_HEIGHT
const ICE = Color("#dcf5ff")
var trail: Array[Vector3] = []
var dots = PackedVector3Array()
var was_in_space = false
var entered = -10.0

func _init():
	# Stable near and far reference points, kept separate from simulation RNG.
	var rng = RandomNumberGenerator.new()
	rng.seed = 71946
	for i in 235:
		dots.append(Vector3(rng.randf(),rng.randf(),rng.randf()))

func clear_trail():
	trail.clear()
	was_in_space=false
	entered=-10.0

# Pierwsze pułapy są w metrach, wyższe w ułamkach progu z Data.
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
	var high=v.SKY.lerp(Color("#73b5c8"),v.sea).lerp(Color("#78b3cf"),v.desert)
	var low=Color("#eaf5e6").lerp(Color("#fdf0be"),v.desert)
	high=high.lerp(Color("#2489c3"),clear).lerp(Color("#154e9b"),upper)
	low=low.lerp(Color("#d3f0fc"),clear).lerp(Color("#a9e3f1"),upper)
	high=high.lerp(Color("#142748"),night).lerp(Color("#16275c"),twilight).lerp(Color("#080e27"),orbit)
	low=low.lerp(Color("#5487aa"),night).lerp(Color("#489dd5"),twilight).lerp(Color("#223369"),orbit)
	var mid=high.lerp(low,.57-.28*twilight)
	v._grad(0,460,high,mid)
	v._grad(460,340,mid,low)
	if night>.001:_aurora(v,night)
	var sun=(.82*clear+.18*v.desert)*(1.0-night)*(1.0-smoothstep(.40,.81,altitude))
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
	# Delikatny blask, bez rozbłysków w osi gracza.
	var x=1020-86*sin(v.travel*.000012)-241*v.polar
	var y=134+163*smoothstep(.025,.73,altitude)
	var size=55+9*v.desert
	v._blit("sky_glow",x-300,y-300,600,600,Color(1,.93,.58,.54*a))
	v._blit("sky_rays",x-873,y+30,920,650,Color(1,.97,.78,.20*a))
	v._dot(x,y,size+12,Color(1,.95,.66,.30*a))
	v._dot(x,y,size,Color(1,.98,.85,a))

func _galaxy(v,dusk,orbit):
	# Mgławica dryfuje wolniej niż poszczególne gwiazdy.
	var y=155+65*sin(v.rise*.000042)+24*sin(v.travel*.000019)
	var x=440+230*sin(v.travel*.000026)
	v._move_canvas(x,y,-.36,1.0)
	v._blit("nebula",-1300,-288,2600,576,Color(1,1,1,.22*dusk+.36*orbit))
	v._reset()

func _aurora(v,opacity):
	for layer in 3:
		var pts=PackedVector2Array()
		var cols=PackedColorArray()
		var faces=PackedInt32Array()
		var hue=[Color("#99f3c9"),Color("#7bf5e8"),Color("#b5acff")][layer]
		for i in range(-8,1300,16):
			var u=(i+v.travel*.025)*.006+v.clock*.45+layer*.4
			var y=192+33*layer+52*sin(u*.58)+31*cos(u*1.6)+260*(1.0-exp(-v.rise/8200.0))
			# Keep adjoining strips connected as the wave bends.
			var k=pts.size()
			pts.append(Vector2(i,-22))
			pts.append(Vector2(i,y))
			pts.append(Vector2(i,y+10))
			cols.append(Color(hue,0.0))
			cols.append(Color(hue,opacity*(.17+.055*cos(2.4*u)+.027*sin(6.7*u))))
			cols.append(Color(hue,0.0))
			if k>0:
				faces.append_array(PackedInt32Array([k-3,k-2,k,k,k-2,k+1,k-2,k-1,k+1,k+1,k-1,k+2]))
		RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),faces,pts,cols)
	var my=133+190*(1.0-exp(-v.rise/11500.0))
	v._blit("crescent",980,my-44,88,88,Color(1,1,.93,opacity))

func _flock(v,opacity):
	var ink=Color(v.DARK,opacity)
	for j in 3:
		var bx=fposmod(1104-v.travel*.16-v.clock*18+j*61+80,1580)-80
		var by=193+29*j+sin(v.clock*3+j)*6+v.rise*.48
		if by>840:continue
		v._move_canvas(bx,by,.06,1-j*.1)
		var sy=sin(5.15*v.clock+j*.94)*11-4
		v._poly([-26,2,-14,0,-10,-4,-3,-5,2,-2,18,3,7,2,2,5,-11,4],Color("#fffef1",opacity),ink,1.0)
		v._poly([-21,-1,-35,2,-20,1],Color("#d77442",opacity))
		v._poly([-4,-2,4,sy-2,21,sy-3,7,sy+3,0,2],Color(v.WHITE,opacity),ink,1.2)
		v._reset()

# Dalekie grzbiety nie zmieniają położenia przy przekraczaniu granic stref.
# Znikają za bliższymi pagórkami i chmurami albo pod dolną krawędzią.
func _horizon(v,night,low):
	if 341+v.rise*.008>800:return
	var haze=low.lerp(Color("#fef9dd"),.23*(1.0-night))
	var top=431+v.rise*.016
	v._grad(top-116,165,Color(haze,0),Color(haze,.56))
	v._grad(top+49,270,Color(haze,.56),Color(haze,0))
	var clarity=(.20+.80*smoothstep(0,2600,v.rise))*(1.0-.82*v.sea)
	var color=Color.WHITE.lerp(Color("#ffc68c"),v.desert*.84).lerp(Color("#557aa8"),night)
	for j in 2:
		var rate=.008+.006*j
		var y=341+54*j+v.rise*rate
		if y>800:continue
		var width=700+187*j
		var x=fposmod(517*j-v.travel*rate,width)-width
		var alpha=clarity*(.50+.18*j)
		while x<1280:
			v._blit("alps",x,y,width,275,Color(color,alpha))
			x+=width
		# Podnóża zanurzają się we mgle, bez prostokątnego końca tekstury.
		if y+275<800:
			var foot=color*Color("#709bbd")
			v._grad(y+275,108,Color(foot,alpha),Color(foot,0))
	var ridge=Color("#78acac").lerp(Color("#d4ae83"),v.desert)
	ridge=ridge.lerp(Color("#73b0c1"),v.sea).lerp(Color("#638fb1"),v.polar)
	var relief=1.0-.76*v.sea+.64*v.polar
	for j in 3:
		var rate=.027+.018*j
		var baseline=464+j*64+v.rise*rate
		if baseline>895:continue
		var pts=PackedVector2Array()
		var tint=low.lerp(ridge,.54+.15*j).lerp(Color("#355882"),night*.85)
		for x in range(-12,1308,12):
			var q=(x+v.travel*rate)/(147.0-21*j)+j*8
			var valley=.71*sin(q)+.32*sin(q*2.7+1.9)+.12*sin(q*5.2)
			var edge=baseline+relief*(28+6*j)*valley
			pts.append(Vector2(x,edge))
		pts.append(Vector2(1296,985))
		pts.append(Vector2(-12,985))
		v.draw_colored_polygon(pts,Color(tint,.53+.09*j))

# Pokład chmur przecina zbocza. Wyżej spłaszcza się, a za jego grzbietem
# widać łuk Ziemi, zanim ostatnia ławica opuści dół ekranu.
func _deck(v,altitude,night):
	var high=smoothstep(.04,.59,altitude)
	var thin=smoothstep(.42,.83,altitude)
	var distant=Color("#bde0ef").lerp(Color("#658dc0"),thin).lerp(Color("#446a94"),night)
	var close=Color("#fffcf0").lerp(Color("#c8e3ff"),thin).lerp(Color("#6893b5"),night)
	var base=534+85*(1.0-exp(-v.rise/13000.0))+239*smoothstep(.56,.96,altitude)
	var a=smoothstep(-600,2400,v.rise)*(1.0-.62*smoothstep(.57,.97,altitude))
	for j in 3:
		var rate=[.018,.046,.091][j]
		var width=[780,1020,1350][j]
		var x=fposmod(294*j-v.travel*rate,width)-width
		var height=(165+62*j)*(1.0-high*.58)
		var y=base+(69+high*10)*j-.37*height
		if y>800:continue
		var tint=distant.lerp(close,.5*j)
		while x<1280:
			v._blit("cloudbank",x,y,width,height,Color(tint,a))
			x+=width
		if y+height<800:
			var shade=tint*Color("#c1d9ec")
			v._grad(y+height,801-y-height,Color(shade,a),Color(shade,a))

# Obiekty mają własny pułap i ten sam współczynnik paralaksy w obu osiach.
# Pilot oraz zegary są rysowane później i naturalnie zasłaniają sylwetki.
func _lift(v,level):
	return v._lift_camera(v._elevation(level))

func _flyby(v,key,span,rate,phase,level,drift,angle,scale,opacity):
	if opacity<.002:return
	var size=v.art[key].get_size()/1.6*scale
	var edge=size.length()*.54
	var x=fposmod(phase-v.travel*rate+v.clock*drift,span)-edge
	var y=315+(v.rise-_lift(v,level))*rate+10*sin(.65*v.clock)
	if x>1280+edge or y< -edge or y>800+edge:return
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
	_cloud_layer(v,puffs,Vector2(.115,.19),641,459,119,Vector2(.44,.74),light*.64,41)
	_flyby(v,"balloon",2450,.29,1390,88,0,.06*sin(v.clock*1.6),.82,.91*(1.0-night))
	_flyby(v,"airship",2130,.128,1180,352,10,.018*sin(v.clock*.8),.9,.89*light)
	_flyby(v,"airliner",2270,.07,-465,SPACE*.242,138,-.11,1.05,.86*light)
	_flyby(v,"probe",1863,.041,1610,SPACE*.49,0,.068*sin(v.clock),.72,.88)
	# Pasmo średnie i pierwsze bliskie obłoki można mijać już nad rampą.
	puffs.x=_lift(v,5)
	puffs.y=_lift(v,16)
	_cloud_layer(v,puffs,Vector2(.343,.475),997,598,235,Vector2(.79,1.13),light*.77,851)
	_cloud_layer(v,puffs,Vector2(.56,.77),1610,876,46,Vector2(1.16,1.55),light*.30,607)
	_cloud_layer(v,wisps,Vector2(.13,.21),728,330,351,Vector2(.65,1.00),light*.59,53,true)
	_cloud_layer(v,wisps,Vector2(.32,.51),977,449,105,Vector2(1.04,1.41),light*.49,301,true)
	wisps.x=_lift(v,6)
	wisps.y=_lift(v,18)
	_cloud_layer(v,wisps,Vector2(.70,.92),1400,706,190,Vector2(1.46,1.91),light*.26,207,true)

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
	var tint=Color.WHITE.lerp(Color("#87b8de"),v.polar*.68)
	for row in range(ceili((mid-pad)/space_y),floori((mid+pad)/space_y)+1):
		var depth=v._rand(row*131+seed_id+7907)
		var rate=lerpf(flow.x,flow.y,depth)
		var size=lerpf(sizes.x,sizes.y,depth)
		var spacing=space_x*rate/mean
		var margin=(153 if wisp else 171)*size*1.05+2
		var ox=v.travel*rate-spacing*v._rand(row+seed_id)
		for col in range(ceili((ox-margin)/spacing-.35),floori((1280+ox+margin)/spacing)+1):
			var k=seed_id+row*7907+col*13
			var x=(col+.35*v._rand(k+5))*spacing-ox
			var jitter=(v._rand(k+1)-.5)*space_y*(.48 if wisp else .34)
			var level=(380.0-start-row*space_y-jitter)/mean
			var y=380.0+(v.rise-level)*rate
			if y< -max_height*.5 or y>800+max_height*.5:continue
			var scale=size*(.95+.10*v._rand(k+3))
			var width=(306 if wisp else 342)*scale
			var height=(41 if wisp else 156)*scale*(.68+.37*v._rand(k+6))
			if x< -width*.5 or x>1280+width*.5 or y< -height*.5 or y>800+height*.5:continue
			var a=alpha*(1.0-smoothstep(band.z,band.w,level))*(.73+.27*v._rand(k+4))
			if band.y>0:a*=smoothstep(band.x,band.y,level)
			if a<.002:continue
			var shape="cirrus" if wisp else ("cloud" if v._rand(k+7)<.61 else "tuft")
			v._blit(shape,x-width*.5,y-height*.5,width,height,Color(tint,a))

func _stars(v,a):
	for i in range(48,dots.size()):
		var p=dots[i]
		var depth=.0015+.014*p.z*p.z
		var x=fposmod(p.x*1344-v.travel*depth,1344)-32
		var y=fposmod(p.y*860+v.rise*depth,860)-30
		var intensity=(.39+.46*p.z+.095*sin(v.clock*1.7+i))*a
		if p.z>.935:
			var r=4+3*sin(i)
			v._blit("spark",x-r,y-r*1.27,r*2,r*2.54,Color(1,1,1,intensity))
		else:
			var tint=Color("#ffe9b7") if i%7==0 else ICE
			var d=1.3+2.35*p.z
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
	var sea=Color("#2363b5").lerp(Color("#113879"),beyond)
	# The bottom edge extends below the viewport, including the sides.
	var surface=PackedVector2Array()
	var colors=PackedColorArray()
	for x in range(-10,1300,15):
		surface.append(Vector2(x,center.y-sqrt(radius*radius-pow(x-640,2))))
		colors.append(Color(Color("#64cfed"),opacity))
	for x in [1300,-10]:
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
	var indices=PackedInt32Array()
	var heights=[-40,-15,0,9,38,77,137]
	var intensity=[0,.36,.95,.53,.27,.12,0]
	var n=heights.size()
	var spread=asin(minf(.95,668.0/(radius-40)))
	for i in 49:
		var normal=Vector2.from_angle(lerpf(-spread,spread,i/48.0)-PI*.5)
		for j in n:
			vertices.append(center+normal*(radius+heights[j]))
			colors.append(Color(ICE.lerp(Color("#318dee"),smoothstep(0,70,heights[j])),opacity*intensity[j]))
			if i>0 and j>0:
				var k=i*n+j
				indices.append_array(PackedInt32Array([k-n-1,k-n,k-1,k-1,k-n,k]))
	RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),indices,vertices,colors)

func _belt(v,center,radius,key,offset,a,scale):
	# A pair of adjacent texture tiles; angles are continuous at the seam.
	var span=1660.0*scale
	var x=-fposmod(offset,span)-span
	var deep=465.0
	while x<1050:
		if x+span> -1050:
			var vertices=PackedVector2Array()
			var uv=PackedVector2Array()
			var indices=PackedInt32Array()
			for i in 57:
				var u=i/56.0
				var normal=Vector2.from_angle((x+span*u)/radius-PI*.5)
				vertices.append(center+normal*(radius-2))
				vertices.append(center+normal*(radius-deep))
				uv.append(Vector2(u,0))
				uv.append(Vector2(u,1))
				if i>0:
					var j=i*2
					indices.append_array(PackedInt32Array([j-2,j-1,j,j,j-1,j+1]))
			RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),indices,vertices,PackedColorArray([Color(1,1,1,a)]),uv,PackedInt32Array(),PackedFloat32Array(),v.art[key].get_rid())
		x+=span

func _orbit(v,h):
	var a=smoothstep(.78,.995,h)
	var x=955+159*sin(v.travel*.00003)
	var y=114+143*smoothstep(.78,1.93,h)+31*sin(v.travel*.000012)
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
	var visibility=clampf(.36*smoothstep(7,28,speed)+.39*power+.20*boost,0,1)
	var streaks=smoothstep(11,54,speed)*(.55+.35*power)+.25*boost
	if streaks>.01 and speed>1.0:
		var yscale=(v._elevation(f.y+.05)-v._elevation(f.y))/.05
		var dir=Vector2(f.vx*v.landscape.DENSITY,-f.vy*yscale).normalized()
		var tint=v.WHITE.lerp(ICE,smoothstep(.37,.95,f.y/SPACE))
		_streaks(v,dir,tint,streaks,power,speed)
	_trail(v,visibility,power)

func _streaks(v,dir,tint,streaks,power,speed):
	# Jeden bufor dla całego ekranu. Wyższe prędkości wydłużają
	# odcinek rozmycia, aby ruch był płynny również w 30 kl./s.
	var length=10+(.64*minf(speed,205))*(.74+.26*power)+17*v.throttle
	var pts=PackedVector2Array()
	var cols=PackedColorArray()
	var faces=PackedInt32Array()
	for i in 35:
		var p=dots[i]
		var depth=.24+p.z*.55
		var x=fposmod(1680*p.x-v.travel*depth,1680)-200
		var y=fposmod(1200*p.y+v.rise*depth,1200)-200
		var head=Vector2(x,y)
		var tail=head+dir*length*(.50+.67*p.z)
		var d=Geometry2D.get_closest_point_to_segment(v.actor,head,tail).distance_to(v.actor)
		var alpha=streaks*(.23+.40*p.z)*smoothstep(107,273,d)
		alpha*=smoothstep(100,256,head.distance_to(Vector2(116,83)))
		if alpha<.012:continue
		var n=dir.orthogonal()*(1.15+.95*p.z)
		var bright=Color(tint,alpha)
		var clear=Color(tint,0)
		var k=pts.size()
		pts.append_array(PackedVector2Array([head-n,head,head+n,tail-n*.35,tail,tail+n*.35]))
		cols.append_array(PackedColorArray([clear,bright,clear,clear,clear,clear]))
		faces.append_array(PackedInt32Array([k,k+1,k+3,k+3,k+1,k+4,k+1,k+2,k+5,k+1,k+5,k+4]))
	if not pts.is_empty():
		RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),faces,pts,cols)

func _trail(v,amount,power):
	# A historical sample keeps world coordinates. Always project it
	# through today's camera, including the nonlinear height scale.
	var f=v.f
	var pos=Vector2(f.x/v.dist_scale,f.y)
	var age_limit=lerpf(.38,.17,power)
	if not trail.is_empty() and v.clock-trail[-1].z>.12:
		trail.clear()
	while not trail.is_empty() and v.clock-trail[0].z>age_limit:trail.pop_front()
	if trail.is_empty() or v.clock>trail[-1].z:
		trail.append(Vector3(pos.x,pos.y,v.clock))
	if amount<.01 or trail.size()<3:return
	var path=PackedVector2Array([v.actor])
	var strength=PackedFloat32Array([1.0])
	var elevation=v._elevation(pos.y)
	for j in range(trail.size()-2,-1,-1):
		var p=trail[j]
		var point=v.actor+Vector2((p.x-pos.x)*v.scale_x,elevation-v._elevation(p.y))
		if path[-1].distance_squared_to(point)<.25:continue
		path.append(point)
		strength.append(1.0-(v.clock-p.z)/age_limit)
	if path.size()<3:return
	# Shared normals remove the gaps between consecutive segments during
	# tight turns. Blend across adjacent points before offsetting the wake.
	var left=PackedVector2Array()
	var right=PackedVector2Array()
	var colors=PackedColorArray()
	for i in range(path.size()):
		var prev=path[maxi(0,i-1)]
		var next=path[mini(path.size()-1,i+1)]
		var center=path[i]
		if i>0 and i<path.size()-1:
			center=(prev+center*4+next)/6
		var q=strength[i]
		var n=(next-prev).normalized().orthogonal()*(8+10*(1-q))
		left.append(center+n)
		right.append(center-n)
		colors.append(Color(ICE,amount*q*q*.86))
	var width=1.65+power*.78
	v.draw_polyline_colors(left,colors,width,true)
	v.draw_polyline_colors(right,colors,width,true)

func prepare(v):
	v._svg("sky_glow",300,300,"""
	<defs><radialGradient id="glow"><stop offset="0" stop-color="#fffcdc"/>
	<stop offset=".35" stop-color="#fffcdc" stop-opacity=".54"/>
	<stop offset="1" stop-color="#fffcdc" stop-opacity="0"/></radialGradient></defs>
	<circle cx="150" cy="150" r="150" fill="url(#glow)" stroke="none"/>""",1.0)
	v._svg("sky_rays",460,325,"""
	<defs><linearGradient id="beam" x1="1" y1="0" x2=".6" y2="1">
	<stop offset="0" stop-color="#fffceb"/><stop offset="1" stop-color="#fffceb" stop-opacity="0"/></linearGradient></defs>
	<path d="M413 5L0 237L6 255L421 5ZM415 11L31 296L185 320L427 15ZM434 12L247 310L296 320L438 15ZM446 16L368 312L389 312L449 13Z" fill="url(#beam)" stroke="none"/>""",1.0)
	v._svg("nebula",1000,300,"""
	<defs><radialGradient id="veil"><stop stop-color="#a88bef" stop-opacity=".68" offset="0"/>
	<stop offset="1" stop-color="#745bf0" stop-opacity="0"/></radialGradient>
	<radialGradient id="mist"><stop stop-color="#5ab0f5" stop-opacity=".47" offset="0"/>
	<stop offset="1" stop-color="#4682de" stop-opacity="0"/></radialGradient></defs>
	<g stroke="none" fill="url(#veil)"><ellipse cx="512" cy="144" rx="480" ry="80"/>
	<ellipse cx="381" cy="175" rx="151" ry="86"/><ellipse cx="665" cy="101" rx="200" ry="77"/></g>
	<g stroke="none" fill="url(#mist)"><ellipse cx="525" cy="100" rx="219" ry="88"/>
	<ellipse cx="622" cy="192" rx="233" ry="91"/><ellipse cx="203" cy="125" rx="182" ry="83"/></g>""",1.0)
	v._svg("alps",824,258,"""
	<g stroke="none">
	<path d="M0 204L88 124L111 132L218 42L260 67L337 136L386 117L418 142L451 79L486 83L546 8L593 75L608 71L685 158L753 139L824 204V258H0Z" fill="#709bbd"/>
	<path d="M57 155L88 124L62 178L218 42L182 122L201 125L127 208L243 132L337 136L301 176L386 117L352 213L451 79L444 155L546 8L511 107L528 104L452 216L546 173L608 71L595 140L623 156L588 224L753 139L708 245H0V204Z" fill="#a5cbda"/>
	<path d="M147 101L218 42L260 67L303 107L232 78L229 101L206 84L163 121L185 88ZM486 83L546 8L593 75L605 72L624 90L599 89L605 110L559 69L565 86L534 58L499 104L517 68Z" fill="#f3fbff"/>
	</g>""",1.0)
	v._svg("cloudbank",1024,230,"""
	<g stroke="none">
	<path d="M0 77Q32 86 55 65Q61 32 114 47C135 4 204 4 211 55Q257 47 263 76Q302 47 333 74Q335 37 390 54Q457 10 501 48Q534 29 557 66Q609 55 642 90Q662 60 704 67Q732 20 790 42Q822 4 872 15Q920 25 927 62Q969 38 994 66Q1000 74 1024 77V230H0Z" fill="#fffdf5"/>
	<path d="M0 111Q56 123 103 83Q176 93 204 56Q214 109 268 88Q337 123 381 66Q437 72 493 48Q541 110 610 92Q691 125 725 81Q790 91 821 43Q858 85 929 69Q985 111 1024 111V230H0Z" fill="#dbeaf6"/>
	<path d="M0 137Q39 128 58 141Q98 99 161 123Q192 106 258 145Q314 104 351 132Q394 83 464 115Q522 84 571 126Q623 112 657 157Q683 127 740 144Q773 98 844 121Q915 90 960 135Q978 127 1024 137V230H0Z" fill="#f6fbfe"/>
	<path d="M0 199Q46 203 89 163Q125 179 170 142Q234 181 275 166Q313 183 369 149Q420 164 464 130Q490 149 515 139Q581 184 624 159Q669 198 752 170Q812 183 847 140Q888 159 927 141Q961 193 1024 199V230H0Z" fill="#c1d9ec"/>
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
	v._svg("crescent",88,88,'<path d="M56 3A43 43 0 1 0 85 57A39 39 0 0 1 56 3Z" fill="white" stroke="none"/>')
	v._svg("tuft",342,156,"""
	<path d="M5 117Q5 104 36 102Q44 72 77 84C63 28 142 -9 169 56Q217 34 234 76Q272 64 288 98Q337 95 339 116Q323 128 257 123Q218 152 165 136Q151 149 98 127Q26 137 5 117Z" fill="#fffcf5" stroke="#7392a4" stroke-width="1.25"/>
	<path d="M7 117Q36 128 78 114Q84 134 132 112Q155 130 190 116Q203 127 252 112L281 116L338 115Q316 128 256 123Q215 152 165 136Q147 150 98 127Q26 137 7 117Z" fill="#d0e3f4" stroke="none"/>
	<path d="M75 82Q82 93 98 91M165 51Q174 59 169 73M229 69Q236 81 234 86" stroke="#7191a2" stroke-width="1.2"/>
	""")
	v._svg("star_dot",10,10,'<circle cx="5" cy="5" r="4" fill="white" stroke="none"/>')
	v._svg("spark",18,22,'<path d="M9 0L11 9L18 11L11 13L9 22L7 13L0 11L7 9Z" fill="#fffade" stroke="none"/>')
	v._svg("cirrus",306,41,"""
	<path d="M2 28Q45 16 81 20L131 15Q138 8 155 12Q185 -4 230 14L298 18L257 21L305 26L201 29Q139 42 94 32Z" fill="#fffffa" stroke="none"/>
	<path d="M41 36L172 35L143 40ZM4 18L25 16L69 16Z" fill="#d2e7fb" stroke="none"/>
	""")
	v._svg("coast",1660,465,"""
	<g stroke="#bce9bf" stroke-width="9" fill="#6dbf9a">
	<path d="M92 37L126 16L279 4L367 15L384 32L482 23L605 47L692 82L669 98L594 92L564 135L482 140L470 161L396 167L354 209L275 195L296 229L336 225L361 291L423 325L458 440L296 457L250 376L181 348L200 272L155 258L187 209L127 159L160 114L103 116L121 102L70 85Z"/>
	<path d="M701 132L760 111L846 146L909 144L932 181L1027 246L982 308L918 327L870 387L757 429L722 322L743 294L702 244L641 233L634 196L678 163Z"/>
	<path d="M1035 31L1212 12L1283 28L1392 21L1544 56L1581 85L1497 93L1458 151L1402 138L1351 170L1293 145L1242 185L1228 130L1158 124L1118 93L1021 91L969 61Z"/>
	<path d="M1202 341L1300 281L1396 295L1430 334L1415 425L1304 396L1251 411Z"/>
	<path d="M617 109L652 112L627 132L605 131ZM1357 206L1449 179L1397 214L1320 229ZM541 272L564 285L530 311L520 282Z"/>
	</g>
	<g fill="#4a9c8b" stroke="none">
	<path d="M122 59L318 37L299 56L380 64L426 41L489 73L562 85L465 101L384 141L294 125L234 151L190 161L221 104L149 91L193 78Z"/>
	<path d="M781 223L843 184L893 210L875 229L952 253L842 315L806 386L753 318Z"/>
	<path d="M1066 48L1255 31L1310 77L1368 39L1488 63L1388 82L1309 119L1281 93L1162 100Z"/>
	</g>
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
	</g>""",1.0)
	v._svg("moon",180,180,"""
	<circle cx="90" cy="90" r="87" fill="#eae6d1" stroke="#fff5c7" stroke-width="3"/>
	<path d="M113 6A87 87 0 1 1 20 142Q105 180 139 101Q162 39 113 6Z" fill="#a5abc6" stroke="none"/>
	<g stroke="none" fill="#c6c6c2">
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
