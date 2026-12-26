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
	if night>.001:_aurora(v,night,high.lerp(mid,.31))
	var sun=v.desert*(1.0-v.polar)*(1.0-upper)
	if sun>.01:
		var y=174+v.rise*.055
		v._dot(1030,y,78,Color(1,.93,.6,.35*sun))
		v._dot(1030,y,62,Color(1,.96,.78,sun))
	var stars=maxf(night,smoothstep(240,825,h))
	if stars>.001:_stars(v,stars)
	if h>365:_earth(v,h)
	if h>540:_orbit(v,h)
	_clouds(v,h,night)
	if h<94 and v.polar<.8:_flock(v)
	if h>=SPACE:
		v.zone="Kosmos"
		if not was_in_space:
			entered=v.clock
			was_in_space=true
	elif h>=635:v.zone="Pod gwiazdami"
	elif h>=192:v.zone="Stratosfera"
	elif h>=64:v.zone="Nad chmurami"
	elif h>=31:v.zone="W chmurach"

func _aurora(v,opacity,sky):
	for layer in 3:
		var pts=PackedVector2Array()
		var cols=PackedColorArray()
		var hue=[Color("#99f3c9"),Color("#7bf5e8"),Color("#b5acff")][layer]
		for i in range(-3,1290,16):
			var u=(i+v.travel*.025)*.006+v.clock*.45+layer*.4
			var y=192+33*layer+52*sin(u*.58)+31*cos(u*1.6)+v.rise*.038
			pts.append(Vector2(i,y))
			cols.append(Color(hue,opacity*(.1+(.25+.75*v._rand(i+17))*.16)))
		for i in range(1277,-4,-16):
			pts.append(Vector2(i,-22))
			cols.append(Color(hue,0.0))
		v.draw_polygon(pts,cols)
	var my=133+v.rise*.03
	v._dot(1024,my,44,Color(1,1,.91,opacity))
	v._dot(1043,my-10,40,Color(sky,opacity))

func _flock(v):
	for j in 3:
		var bx=fposmod(1104-v.travel*.16-v.clock*18+j*61+80,1580)-80
		var by=193+29*j+sin(v.clock*3+j)*6+v.rise*.48
		if by>840:continue
		v._move_canvas(bx,by,.06,1-j*.1)
		var sy=sin(5.15*v.clock+j*.94)*11-4
		v._poly([-26,2,-14,0,-10,-4,-3,-5,2,-2,18,3,7,2,2,5,-11,4],Color("#fffef1"),v.DARK,1.0)
		v._poly([-21,-1,-35,2,-20,1],Color("#d77442"))
		v._poly([-4,-2,4,sy-2,21,sy-3,7,sy+3,0,2],v.WHITE,v.DARK,1.2)
		v._reset()

# Layers continue above the first bank. Sample only cells crossing the viewport.
# The same cloud comes back when the bird dives. No random respawns on screen.
func _clouds(v,h,night):
	var light=1.0-.76*night
	var vanish=1.0-smoothstep(345,785,h)
	if vanish<=0:return
	# Lower deck beyond the second ridge, well below the passing clouds.
	var bank=smoothstep(17,61,h)*(1.0-smoothstep(165,410,h))
	if bank>.005:
		for j in 2:
			var rate=.085+.073*j
			var offset=v.travel*rate
			for i in range(floori((offset-330)/320),ceili((offset+1590)/320)):
				var x=i*320-offset+53*j
				var y=571+j*121+v.rise*.027+v._rand(i+36)*49
				var size=1.36+v._rand(i+j*43)*.66
				v._blit("bank",x-171*size,y-size*58,342*size,size*132,Color(1,1,1,bank*light*(.73+.27*j)))
	_cloud_layer(v,.103,579,400,142,.40,.42,vanish*light*.90,41)
	if h>16 and h<184 and night<.87:
		var bx=fposmod(1755-v.travel*.226,2840)-150
		var by=293+(v.rise-1020)*.216+17*sin(v.clock*.8)
		var a=smoothstep(16,53,h)*(1.0-smoothstep(125,184,h))*(1.0-night)
		v._move_canvas(bx,by,.06*sin(v.clock*1.6),.75)
		v._blit("balloon",-58,-90,116,180,Color(1,1,1,a))
		v._reset()
	_cloud_layer(v,.39,888,516,332,.48,.84,vanish*light*.92*smoothstep(4,14,h),851)
	_cloud_layer(v,.86,1170,691,28,.98,1.1,light*.58*smoothstep(7,25,h)*(1.0-smoothstep(143,395,h)),607)
	# Slim strips of high-altitude vapour move faster than the horizon.
	if h>25:
		_cloud_layer(v,.53,744,308,105,.72,1.10,vanish*light*.66*smoothstep(25,109,h),301,true)

func _cloud_layer(v,rate,space_x,space_y,start,sz,spread,alpha,seed_id,wisp=false):
	if alpha<=.005:return
	var tx=v.travel*rate
	var ty=v.rise*rate+start
	var margin=490 if not wisp else 345
	for row in range(floori((-ty-235)/space_y),ceili((935-ty)/space_y)+1):
		var ox=tx-space_x*v._rand(row+seed_id)
		for col in range(floori((ox-margin)/space_x),ceili((1280+ox+margin)/space_x)):
			var k=seed_id+row*7907+col*13
			var x=col*space_x-ox+.35*space_x*v._rand(k+5)
			var y=row*space_y+ty+(v._rand(k+1)-.5)*space_y*.62
			var scale=sz+spread*v._rand(k+3)
			var width=(306 if wisp else 342)*scale
			var height=(41 if wisp else 156)*scale*(.68+.37*v._rand(k+6))
			if x< -width*.56 or x>1280+width*.56 or y< -height*.52 or y>800+height*.52:continue
			var a=alpha*(.73+.27*v._rand(k+4))
			var shape="cirrus" if wisp else ("cloud" if v._rand(k+7)<.61 else "tuft")
			v._blit(shape,x-width*.5,y-height*.5,width,height,Color(1,1,1,a))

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
		var sy=fposmod(v.rise*.128,1000)-100
		v._move_canvas(sx,sy,-.49+.12*sin(v.clock*1.7),.76)
		v._blit("satellite",-120,-60,240,120,Color(1,1,1,sat))
		v._reset()

# Slipstream direction comes from actual velocity, including a vertical
# component even while the nose is levelling out.
func rush(v):
	var f=v.f
	var flight=Vector2(f.vx,-f.vy)
	var speed=flight.length()
	var power=smoothstep(9.0,88.0,speed)
	var boost=v.throttle
	var visibility=clampf(.60*smoothstep(5,16,speed)+.33*power+.19*boost,0,1)
	var dir=flight.normalized()
	var space=smoothstep(550,950,f.y)
	for i in 48:
		var seed_point=dots[i]
		var depth=.46+seed_point.z*.94
		var x=fposmod(1810*seed_point.x-v.travel*depth,1810)-265
		var y=fposmod(1200*seed_point.y+f.y*29.0*depth,1200)-200
		var p=Vector2(x,y)
		var length=(35.0+52.0*power+boost*21.0)*(.38+seed_point.z)
		var alpha=visibility*(.36+.45*seed_point.z)*smoothstep(80,230,p.distance_to(v.actor))
		if alpha<.012:continue
		var tail=p+dir*length
		var thickness=1.14+1.82*seed_point.z
		var tint=v.WHITE.lerp(ICE,space)
		var n=dir.orthogonal()*thickness*.5
		var bright=Color(tint,alpha)
		v.draw_polygon(PackedVector2Array([p-n,p+n,tail+n*.25,tail-n*.25]),PackedColorArray([bright,bright,Color(tint,0),Color(tint,0)]))
		if space>.0 or seed_point.z>.84:
			v._dot(x,y,thickness*.75,Color(tint,alpha))
	_trail(v,visibility,power)

func _trail(v,amount,power):
	var f=v.f
	# Store samples in world space so the wake bends when the player turns.
	var pos=Vector2(f.x/v.dist_scale,-f.y)
	var age_limit=lerpf(.43,.21,power)
	while not trail.is_empty() and v.clock-trail[0].z>age_limit:trail.pop_front()
	if trail.is_empty() or v.clock>trail[-1].z:
		trail.append(Vector3(pos.x,pos.y,v.clock))
	if amount<.02 or trail.size()<2:return
	var a=amount*.94
	var old=v.actor
	for j in range(trail.size()-2,-1,-1):
		var p=trail[j]
		var ratio=1-(v.clock-p.z)/age_limit
		var delta=(Vector2(p.x,p.y)-pos)*v.scale_x
		var target=v.actor+delta
		var n=(old-target).normalized().orthogonal()
		for side in [-1,1]:
			var edge=n*side*(9+14*(1-ratio))
			v.draw_line(old+edge,target+edge,Color(ICE,a*ratio),1.2+ratio*2.6,true)
		old=target

func prepare(v):
	v._svg("balloon",116,180,"""
	<path d="M37 118L50 158M76 118L66 159" stroke="#584841" stroke-width="3"/>
	<path d="M5 56Q6 6 57 4Q109 4 111 54Q115 96 68 135H46Q3 98 5 56Z" fill="#c85a41" stroke="#803e37" stroke-width="3"/>
	<path d="M57 5Q-4 40 51 134H47Q-34 34 57 5Q139 24 68 134H64Q114 31 57 5Z" fill="#ffdb92" stroke="none"/>
	<path d="M56 5Q33 41 55 134H61Q76 40 56 5Z" fill="#ffefbb" stroke="none"/>
	<path d="M8 78Q61 105 109 73Q101 103 68 135H46Q16 108 8 78Z" fill="#96413c" opacity=".29" stroke="none"/>
	<path d="M44 152H71L68 171H47Z" fill="#c29151" stroke="#694039" stroke-width="3"/>
	""")
	v._svg("bank",342,132,"""
	<path d="M2 91Q19 37 74 61C98 6 155 2 185 50Q232 10 260 48Q308 29 320 79L341 92V132H2Z" fill="#eaf6ff" stroke="none"/>
	<path d="M1 103Q19 65 61 84Q113 27 139 77Q168 61 200 95Q243 55 271 87Q301 68 342 99V132H1Z" fill="#fffdf3" stroke="none"/>
	""")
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
