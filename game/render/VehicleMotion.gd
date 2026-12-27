extends RefCounted

## Oś każdego elementu w układzie modelu 440 × 260 zapisuje generator SVG.
## Ujemny czas oznacza nieruchomą ikonę. Odległość mierzymy po profilu toru.
const Layout = preload("res://render/VehicleLayout.gd")
const Sheet = preload("res://models/vehicles.svg")
const SIZE = Vector2(440,260)
const INK = Color("#342139")
const STEAM = Color("#faffed")
const PIPES = {
	"mower": Vector2(191,61), "tractor": Vector2(361,25),
	"drag": Vector2(143,85), "barrel": Vector2(38,130),
	"kettle": Vector2(46,50), "reaper": Vector2(27,98)
}
const RUNNERS = ["plank","sled","ski"]
const STEPS = 96
var track = PackedFloat32Array()

# Długość łuku, a nie licznik klatek. Próbki liczymy raz na zjazd.
func distance(camera, u: float, speed: float) -> float:
	if track.is_empty():
		track.resize(STEPS+1)
		var prev = Vector2(0, camera.rail(0.0))
		for i in range(1, STEPS+1):
			var t = float(i) / STEPS
			var q = camera._ramp_progress(t, speed)
			var p = Vector2(q * camera.ramp_length, camera.rail(q))
			var scale = camera.track_scale(t)
			track[i] = track[i-1] + p.distance_to(prev) * sqrt(scale) / (camera.PILOT_SCALE * camera.CAR_SCALE)
			prev = p
	var frame = clampf(u,0,1)*STEPS
	var i = mini(floori(frame),STEPS-1)
	return lerpf(track[i],track[i+1],frame-i)


static func paint(c, id: String, rect: Rect2, t = -1.0, travel = 0.0, speed = 0.0,
		spring = 0.0, frame = Transform2D.IDENTITY, kick = 0.0):
	var base: Transform2D = frame * Transform2D(0.0, rect.size / SIZE, 0.0, rect.position)
	var density = Sheet.get_width() / 1760.0
	if t >= 0:
		c.draw_set_transform_matrix(base)
		_trail(c,id,t,speed,kick)
	for part in Layout.PARTS[id]:
		var tag: String = part[0]
		var src: Rect2 = part[1]
		var pivot: Vector2 = part[3]
		var offset = Vector2(0,spring)
		var angle = 0.0
		var tint = Color.WHITE
		if t >= 0:
			var phase = t*6.0 + pivot.x*.043
			match tag:
				"wheel":
					offset.y = 0
					angle = travel / part[4]
				"reel":
					angle = -travel / part[4]
				"piston":
					offset = Vector2.from_angle(travel / part[4]) * 11.0
				"sprig":
					angle = -.42*speed + .21*sin(phase) + .08*sin(t*12)
				"eggs","ore":
					var hop = maxf(0,sin(phase + .012*travel))
					offset.y -= (5 if tag=="eggs" else 3)*hop*hop*(1.0+speed)
					angle = .06*sin(phase)
				"letter","flag","vane","straw","scoop":
					angle = .1*sin(phase) + .04*sin(phase*2.35) - speed*.12
				"duck":
					offset += Vector2(2.5*sin(t*3),3.7*sin(t*5))
					angle = .15*sin(t*4.2)
				"bubbles","drop":
					var f = fposmod(t*.82,1.0)
					offset += Vector2(-f*22.0,-f*30.0) if tag=="bubbles" else Vector2(0,f*f*19)
					tint.a = sin(PI*f)
				"needle":
					angle = -0.75 + 1.8*speed + .42*sin(t*3.8) + .085*sin(t*14.0)
				"bell":
					angle = (.12+.18*speed)*sin(t*12.0)
				"engine":
					offset += Vector2(.9*sin(t*19),1.3*sin(t*24))
					angle = .018*sin(t*21)
				"runner","spoiler":
					angle = .045*sin(t*7) - .17*kick
				"beacon":
					tint = Color(1,.62,.48).lerp(Color(1.25,1.3,1),.5+.5*sin(t*7))
				"shine":
					tint.a = pow(.5+.5*sin(t*4+pivot.x),2.0)
				"flex":
					tint = Color(.62,.85,.98).lerp(Color(1.2,1.2,1.2),.5+.5*sin(t*5))
		var joint = Transform2D(angle, offset+pivot-pivot.rotated(angle))
		c.draw_set_transform_matrix(base * joint)
		c.draw_texture_rect_region(Sheet,Rect2(part[2],src.size),Rect2(src.position*density,src.size*density),tint)
		# Blik pozostaje na górnym rancie felgi, gdy koło się obraca.
		if tag=="wheel" and rect.size.x>242:
			c.draw_set_transform_matrix(base)
			var radius:float=part[4]
			c.draw_arc(pivot,radius*.79,3.54,4.76,8,Color("#fffde17d"),radius*.09,true)
			c.draw_arc(pivot,radius*.82,.46,2.1,10,Color("#22143059"),radius*.15,true)
			c.draw_circle(pivot-Vector2.ONE*radius*.072,radius*.062,Color("#fffbded6"),true,-1,true)
		if id=="plank" and tag=="body" and src.size.x>400 and rect.size.x>242:
			c.draw_line(Vector2(238,188),Vector2(341,188),Color("#8f4b2a"),2.7,true)
			c.draw_line(Vector2(253,190),Vector2(311,190),Color("#ffe576"),2.4,true)
			c.draw_line(Vector2(119,208),Vector2(182,207),Color("#ffbc56"),2.2,true)
			c.draw_line(Vector2(278,217),Vector2(345,216),Color("#df703e"),2.6,true)
			c.draw_line(Vector2(369,214),Vector2(399,184),Color("#59748a"),4,true)
	c.draw_set_transform_matrix(frame)


static func _trail(c, id: String, t: float, speed: float, kick: float):
	if PIPES.has(id):
		var pipe: Vector2 = PIPES[id]
		var water = id=="kettle"
		var count = 5 if water else 3
		for i in count:
			var q = fposmod(t*(1.44 if water else 1.9)+float(i)/count,1.0)
			var shift = Vector2(-(28.0+87*speed)*q,-(34.0 if water else 27.0)*q*q-9*q)
			var center = pipe+shift+Vector2(3*sin(7*q+i),4*cos(6*q+i))
			var r = (5.0+q*12)*(1.0 if water else .78)
			var a = (1.0-q)*(.9 if water else .46+.5*speed)
			c.draw_circle(center,r+2,Color(INK,a*.66),true,-1,true)
			c.draw_circle(center,r,Color(STEAM if water else Color("#b5c6cf"),a),true,-1,true)
	if speed > .04:
		var pale = id=="ski" or id=="sled"
		var tint = Color("#baf8ff") if pale else Color("#ffd15f") if id in ["rail","reaper","plank"] else STEAM
		for i in 6:
			var q = fposmod(t*2.4+i*.618,1.0)
			var p = Vector2((75 if id in RUNNERS else 91)-q*(104+60*speed),226-4*q*(1-q)*(9+5*(i%4)))
			var col = Color(tint,speed*sin(PI*q)*.86)
			if id in ["rail","reaper","plank","ski"]:
				c.draw_line(p,p+Vector2(13+q*10,3-i),col,4.0,true)
			else:
				c.draw_circle(p,4+10*q,col,true,-1,true)
	if kick > 0.0:
		# Krótkie kreski odrzutu na zielonym polu. E nadal obsługuje fizyka.
		var at = Vector2(51,178)
		for i in 3:
			var d = Vector2.from_angle(PI+.34*(i-1))
			var a = at + d*23
			var b = at + d*(36+(63 if i==1 else 39)*kick)
			c.draw_line(a,b,Color(INK,kick),14,true)
			c.draw_line(a,b,Color("#ffb332",kick),9,true)
			c.draw_line(a,b,Color(STEAM,kick),4,true)
