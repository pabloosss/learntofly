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

func paint(v,h):
	var clear=smoothstep(8,78,h)
	var upper=smoothstep(54,245,h)
	var twilight=smoothstep(210,580,h)
	var orbit=smoothstep(440,SPACE,h)
	var night=v.polar*(1.0-smoothstep(110,510,h))
	var high=v.SKY.lerp(Color("#73b5c8"),v.sea).lerp(Color("#78b3cf"),v.desert)
	var low=Color("#eaf5e6").lerp(Color("#fdf0be"),v.desert)
	high=high.lerp(Color("#318bcb"),clear).lerp(Color("#17489c"),upper)
	low=low.lerp(Color("#cfefff"),clear).lerp(Color("#83daef"),upper)
	high=high.lerp(Color("#142748"),night).lerp(Color("#16275c"),twilight).lerp(Color("#090f28"),orbit)
	low=low.lerp(Color("#5487aa"),night).lerp(Color("#438fcb"),twilight).lerp(Color("#283973"),orbit)
	var mid=high.lerp(low,.56-.27*twilight)
	v._grad(0,460,high,mid)
	v._grad(460,340,mid,low)
	if night>.001:_aurora(v,night)
	var sun=v.desert*(1.0-v.polar)*(1.0-upper)
	if sun>.01:
		var y=174+v.rise*.055
		v._dot(1030,y,78,Color(1,.93,.6,.35*sun))
		v._dot(1030,y,62,Color(1,.96,.78,sun))
	var stars=maxf(night,smoothstep(240,825,h))
	if stars>.001:_stars(v,stars)
	if h>365:_earth(v,h)
	if h>540:_orbit(v,h)
	_horizon(v,h,night,low)
	_clouds(v,h,night)
	var flock=(1.0-smoothstep(48,85,h))*(1.0-smoothstep(.35,.8,v.polar))
	if flock>.002:_flock(v,flock)
	if h>=SPACE:
		v.zone="Kosmos"
		if not was_in_space:
			entered=v.clock
			was_in_space=true
	elif h>=635:v.zone="Pod gwiazdami"
	elif h>=192:v.zone="Stratosfera"
	elif h>=64:v.zone="Nad chmurami"
	elif h>=31:v.zone="W chmurach"

func _aurora(v,opacity):
	for layer in 3:
		var pts=PackedVector2Array()
		var cols=PackedColorArray()
		var faces=PackedInt32Array()
		var hue=[Color("#99f3c9"),Color("#7bf5e8"),Color("#b5acff")][layer]
		for i in range(-8,1300,16):
			var u=(i+v.travel*.025)*.006+v.clock*.45+layer*.4
			var y=192+33*layer+52*sin(u*.58)+31*cos(u*1.6)+v.rise*.038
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
	var my=133+v.rise*.03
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

# These ridges sit beyond the last hills of the playable landscape.
# Angular relief fades into haze over the sea and sharpens over polar ice.
func _horizon(v,h,night,low):
	var fade=smoothstep(4,17,h)*(1.0-smoothstep(87,180,h))
	if fade<.001:return
	var ridge=Color("#78acac").lerp(Color("#d4ae83"),v.desert)
	ridge=ridge.lerp(Color("#73b0c1"),v.sea).lerp(Color("#638fb1"),v.polar)
	var relief=1.0-.76*v.sea+.64*v.polar
	var haze=low.lerp(Color("#fef9dd"),.23*(1.0-night))
	var top=431+v.rise*.034
	v._grad(top-116,165,Color(haze,0),Color(haze,.56*fade))
	v._grad(top+49,270,Color(haze,.56*fade),Color(haze,0))
	for j in 3:
		var rate=.022+.021*j
		var baseline=443+j*64+v.rise*rate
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
		v.draw_colored_polygon(pts,Color(tint,fade*(.53+.09*j)))

# All the cloud summits in one layer share a continuous lower fill.
# Individual crests follow the same world coordinates in either direction.
func _deck(v,h,night):
	var strength=smoothstep(24,78,h)*(1.0-smoothstep(173,410,h))
	if strength<.001:return
	for j in 2:
		var rate=.081+.054*j
		var offset=v.travel*rate
		var base=609+j*122+v.rise*(.025+.006*j)
		if base>913:continue
		var tint=Color("#d9edf5").lerp(Color("#fffef2"),.8*j).lerp(Color("#547da4"),night)
		var edge=PackedVector2Array()
		var stride=79+23*j
		var left=floori(offset/stride)-1
		for k in range(left,left+ceili(1280.0/stride)+3):
			var x=k*stride-offset
			var sea_level=base+20*sin(k*.57+j)+11*sin(k*1.41)
			var next=base+20*sin((k+1)*.57+j)+11*sin((k+1)*1.41)
			var amp=11+31*v._rand(k+403*j)
			for i in 9:
				var u=i/9.0
				var y=lerpf(sea_level,next,u)-amp*sqrt(maxf(0,4*u*(1-u)))
				edge.append(Vector2(x+u*stride,y))
		edge.append(Vector2(edge[-1].x,985))
		edge.append(Vector2(edge[0].x,985))
		v.draw_colored_polygon(edge,Color(tint,strength*(.72+.18*j)))
		var shade=Color("#c1d9e7").lerp(Color("#263e68"),night)
		v._grad(base+32,125,Color(shade,0),Color(shade,.68*strength))
		v._grad(base+157,145,Color(shade,.68*strength),Color(shade,0))

# Layers continue above the first bank. Sample only cells crossing the viewport.
# The same cloud comes back when the bird dives. No random respawns on screen.
func _clouds(v,h,night):
	var light=1.0-.63*night
	var vanish=1.0-smoothstep(345,785,h)
	if vanish<=0:return
	_deck(v,h,night)
	_cloud_layer(v,.103,579,400,142,.40,.42,vanish*light*.90,41)
	if h>16 and h<184:
		var bx=fposmod(1755-v.travel*.226,2840)-150
		var by=293+(v.rise-1020)*.216+17*sin(v.clock*.8)
		var a=smoothstep(16,53,h)*(1.0-smoothstep(125,184,h))*(1.0-night)
		v._move_canvas(bx,by,.06*sin(v.clock*1.6),.75)
		v._blit("balloon",-58,-90,116,180,Color(1,1,1,a))
		v._reset()
	_cloud_layer(v,.31,912,550,332,.46,.78,vanish*light*.81*smoothstep(4,14,h),851)
	_cloud_layer(v,.62,1280,716,28,.98,.92,light*.44*smoothstep(7,28,h)*(1.0-smoothstep(143,395,h)),607)
	# Slim strips of high-altitude vapour move faster than the horizon.
	if h>25:
		_cloud_layer(v,.43,860,358,105,.65,.95,vanish*light*.55*smoothstep(25,109,h),301,true)

func _cloud_layer(v,rate,space_x,space_y,start,sz,spread,alpha,seed_id,wisp=false):
	if alpha<=.005:return
	var tx=v.travel*rate
	var ty=v.rise*rate+start
	# Culling includes randomized position, dimensions, and the last
	# partially visible pixel, even for the widest near clouds.
	var margin=(153 if wisp else 171)*(sz+spread)+2
	var pad_y=space_y*.31+(21 if wisp else 78)*(sz+spread)*1.05+2
	for row in range(ceili((-ty-pad_y)/space_y),floori((800-ty+pad_y)/space_y)+1):
		var ox=tx-space_x*v._rand(row+seed_id)
		for col in range(ceili((ox-margin)/space_x-.35),floori((1280+ox+margin)/space_x)+1):
			var k=seed_id+row*7907+col*13
			var x=col*space_x-ox+.35*space_x*v._rand(k+5)
			var y=row*space_y+ty+(v._rand(k+1)-.5)*space_y*.62
			var scale=sz+spread*v._rand(k+3)
			var width=(306 if wisp else 342)*scale
			var height=(41 if wisp else 156)*scale*(.68+.37*v._rand(k+6))
			if x< -width*.56 or x>1280+width*.56 or y< -height*.52 or y>800+height*.52:continue
			var a=alpha*(.73+.27*v._rand(k+4))
			var shape="cirrus" if wisp else ("cloud" if v._rand(k+7)<.61 else "tuft")
			var tint=Color.WHITE.lerp(Color("#87b8de"),v.polar*.68)
			v._blit(shape,x-width*.5,y-height*.5,width,height,Color(tint,a))

func _stars(v,a):
	for i in range(48,dots.size()):
		var p=dots[i]
		var depth=.005+.035*p.z*p.z
		var x=fposmod(p.x*1344-v.travel*depth,1344)-32
		var y=fposmod(p.y*860+v.rise*depth,860)-30
		var intensity=(.42+.4*p.z+.15*sin(v.clock*2.7+i))*a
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
	var opacity=smoothstep(365,680,h)
	var lift=smoothstep(410,1100,h)
	var beyond=1.0-exp(-maxf(0.0,h-1060)/1800.0)
	var radius=lerpf(5280,1640,lift)-625*beyond
	var top=455+65*lift+118*beyond
	var center=Vector2(640,top+radius)
	_halo(v,center,radius,opacity)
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
	_belt(v,center,radius,"coast",v.travel*.063,opacity,1.0)
	_belt(v,center,radius,"weather",v.travel*.092,opacity*.93,.86)
	for i in 9:
		v.draw_arc(center,radius-3.1*i,PI*1.5-.85,PI*1.5+.85,90,Color(ICE,(.79-i*.087)*opacity),4.4,true)
	v.draw_arc(center,radius,PI*1.5-.85,PI*1.5+.85,90,Color(Color.WHITE,opacity),3.0,true)

func _halo(v,center,radius,opacity):
	var vertices=PackedVector2Array()
	var colors=PackedColorArray()
	var indices=PackedInt32Array()
	for i in 81:
		var normal=Vector2.from_angle(lerpf(-.82,.82,i/80.0)-PI*.5)
		for j in 6:
			var u=j/5.0
			vertices.append(center+normal*(radius+118*u*u))
			colors.append(Color(ICE.lerp(Color("#318dee"),smoothstep(0,.63,u)),opacity*.85*pow(1-u,1.8)))
			if i>0 and j>0:
				var k=i*6+j
				indices.append_array(PackedInt32Array([k-7,k-6,k-1,k-1,k-6,k]))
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
	var a=smoothstep(540,950,h)
	var x=fposmod(1460.0-v.travel*.011,1700)-120
	var y=120+150*smoothstep(610,1850,h)+36*sin(v.travel*.00003)
	v._blit("moon",x-85,y-85,170,170,Color(1,1,1,a))
	var sat=smoothstep(785,1060,h)
	if sat>.005:
		var sx=fposmod(1700-v.travel*.248,3370)-150
		var sy=fposmod(v.rise*.128,1030)-115
		v._move_canvas(sx,sy,-.49+.12*sin(v.clock*1.7),.76)
		v._blit("satellite",-120,-60,240,120,Color(1,1,1,sat))
		v._reset()

# Specks cross the frame in the same coordinate system as the passing
# clouds. They only become conspicuous under thrust or at high speed.
func rush(v):
	var f=v.f
	var speed=Vector2(f.vx,f.vy).length()
	var power=smoothstep(14,86,speed)
	var boost=v.throttle
	var visibility=clampf(.27*smoothstep(8,28,speed)+.37*power+.20*boost,0,1)
	var streaks=smoothstep(22,67,speed)*(.55+.35*power)+.27*boost
	if streaks>.01 and speed>.1:
		var yscale=(v._elevation(f.y+.05)-v._elevation(f.y))/.05
		var dir=Vector2(f.vx*v.scale_x,-f.vy*yscale).normalized()
		var tint=v.WHITE.lerp(ICE,smoothstep(550,950,f.y))
		for i in 18:
			var p=dots[i]
			var depth=.38+p.z*.55
			var x=fposmod(1550*p.x-v.travel*depth,1550)-135
			var y=fposmod(1070*p.y+v.rise*depth,1070)-135
			var point=Vector2(x,y)
			var alpha=streaks*(.12+.25*p.z)*smoothstep(148,334,point.distance_to(v.actor))
			if alpha<.014:continue
			var tail=point+dir*(18+43*power+boost*9)*(.60+.55*p.z)
			var n=dir.orthogonal()*(.52+.65*p.z)
			var bright=Color(tint,alpha)
			v.draw_polygon(PackedVector2Array([point-n,point+n,tail+n*.25,tail-n*.25]),PackedColorArray([bright,bright,Color(tint,0),Color(tint,0)]))
	_trail(v,visibility,power)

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
