extends RefCounted

## Marionetka żyje tylko w widoku, od pierwszej klatki katastrofy do wyników.
## Węzły liczymy w pikselach pozy 07 względem ziemi. Kamera nadal może się ruszać.
const Suits = preload("res://render/Costumes.gd")
const Gear = preload("res://render/GearModel.gd")
const INK = Color("#120f0c")
const STEP = 1.0 / 120.0
const S = 243.0 / 350.0
const PIVOT = Vector2(161,74.82)
enum { HIP, BREAST, NECK, HEAD, BILL, WATTLE, KNEE, ANKLE, TOE, FAR_KNEE, FAR_ANKLE,
	FAR_TOE, WING, FAR_WING, TAIL, CREST, TIP }
const BASE = [Vector2(141,101),Vector2(183,94),Vector2(220,84),Vector2(284,66),
	Vector2(344,72),Vector2(261,113),Vector2(101,114),Vector2(45,108),Vector2(8,102),
	Vector2(121,117),Vector2(58,116),Vector2(25,123),Vector2(140,99),Vector2(148,106),
	Vector2(102,57),Vector2(211,54),Vector2(128,47)]
# Promień styku i odwrotność masy. Dziób i pióra ustępują przed cięższym tułowiem.
const RADIUS = [13,12,7,18,6,6,5,8,7,5,8,7,10,9,7,15,7]
const INV = [.32,.32,.72,.36,.83,2.,1.,1.4,1.9,1.,1.4,1.9,1.5,1.5,1.8,2.,2.7]
# Para, podatność na zginanie wyrażona siłą więzu, opcjonalna długość spoczynkowa.
const LINKS = [
	[HIP,BREAST,1.],[BREAST,NECK,1.,46.],[NECK,HEAD,1.,71.],[BREAST,HEAD,.055],
	[HEAD,BILL,1.],[NECK,BILL,.13],[HEAD,WATTLE,.94],[WATTLE,BILL,.15],
	[HIP,KNEE,.98],[KNEE,ANKLE,.98],[ANKLE,TOE,.98],[HIP,ANKLE,.045],[KNEE,TOE,.10],
	[HIP,FAR_KNEE,1.,41.],[FAR_KNEE,FAR_ANKLE,.98],[FAR_ANKLE,FAR_TOE,.98],
	[HIP,FAR_ANKLE,.035],[FAR_KNEE,FAR_TOE,.10],
	[BREAST,WING,1.],[BREAST,FAR_WING,1.],[HIP,TAIL,.98],
	[HEAD,CREST,1.],[CREST,TIP,1.],[HEAD,TIP,.032]]
const FACE_CUT = [263,62,272,46,289,49,293,33,350,34,350,98,286,99,271,101,255,90,255,82,264,75]
const COMB_CUT = [116,0,177,0,211,0,238,0,290,0,290,48,276,51,263,64,263,72,232,82,211,82,178,82,153,82,151,63,176,57,133,56,115,53]
const FOOT_CUT = [0,76,51,76,48,95,60,88,68,95,58,107,39,111,12,109,0,112]
const WING_CUT = [132,100,137,90,149,84,163,85,178,91,184,97,177,102,156,107,140,106]
const TAIL_CUT = [90,39,114,39,118,54,151,57,130,86,125,94,93,91]
const WATTLE_CUT = [252,100,273,101,286,98,289,121,252,127]
var _p := PackedVector2Array()
var _prior := PackedVector2Array()
var _snapshot := PackedVector2Array()
var _drawn := PackedVector2Array()
var _length := PackedFloat32Array()
var _frame := 0
var _unit := 1.0
var _origin := Vector2.ZERO
var _start := Vector2.ZERO
var _spin := 0.0
var _start_angle := 0.0
var _kick := 0.0
var _side := 1.0
var _wall := INF
var _force := 0.0
var _floor_pad := 0.0
var _wet := false
var _landed := -1.0
var _outfit := -1
var _color := Color.WHITE

func _begin(v, shade:Color, hit:Dictionary):
	_unit = v.zoom*S
	_origin.x = v.actor.x
	_start = Vector2(0,-maxf(20,v.ground-v.actor.y)/_unit)
	_start_angle = -v.f.angle
	_outfit = Suits.number(v.f.costume)
	_color = shade*Suits.tint(v.f.costume)
	_wet = v.f.submerged
	var boss:bool = not hit.is_empty() and not hit.broken
	var vx:float = hit.vx if boss else v.f.vx
	var vy:float = hit.vy if boss else v.f.vy
	_side = (-float(hit.side) if boss else (-1.0 if vx<0 else 1.0))
	_force = smoothstep(2.,53.,Vector2(vx,vy).length())
	_kick = _side * (300. + 850.*_force) * (1.3 if boss else .79)
	_spin = _side * (4.8 + 9.0*_force + 2.2*absf(sin(_start_angle)))
	var up := 490. + 465.*_force + clampf(vy*(8. if boss else -8.),-225.,240.)
	if _wet:
		_kick *= .24
		_spin *= .29
		up = 290.
	_wall = -INF if boss else INF
	_floor_pad = 0.
	_frame = 0
	_landed = -1.
	_p.resize(BASE.size())
	_prior.resize(BASE.size())
	_drawn.resize(BASE.size())
	for i in BASE.size():
		var r:Vector2 = (BASE[i]-PIVOT).rotated(_start_angle)
		_p[i] = _start+r
		_floor_pad = maxf(_floor_pad,_p[i].y+RADIUS[i])
		if boss:_wall = maxf(_wall,-_side*_p[i].x+RADIUS[i])
		var vel := Vector2(_kick,-up)+Vector2(-r.y,r.x)*_spin
		# Skrzydła rozchodzą się przy uderzeniu, łapy kopią w przeciwnych fazach.
		if i in [WING,ANKLE,TOE]:vel.y-=460.
		if i in [FAR_WING,FAR_ANKLE,FAR_TOE]:vel.y+=440.
		if i in [TIP,CREST]:vel = vel.lerp(Vector2(vx,-vy).limit_length(39)*12,.63)
		_prior[i] = _p[i]-vel*STEP
	if _length.is_empty():
		for edge in LINKS:
			_length.append(edge[3] if edge.size()>3 else BASE[edge[0]].distance_to(BASE[edge[1]]))

# Sprężysty ogranicznik kąta stawu względem kości nadrzędnej.
func _hinge(a:int,b:int,c:int,limit:float):
	var link := _p[c]-_p[b]
	var rest:float = (BASE[b]-BASE[a]).angle_to(BASE[c]-BASE[b])
	var delta := angle_difference(rest,(_p[b]-_p[a]).angle_to(link))
	_p[c] = _p[b]+link.rotated((clampf(delta,-limit,limit)-delta)*.52-delta*.005)

func _step():
	_snapshot = _p.duplicate()
	_frame+=1
	var age := _frame*STEP
	var floor_y := _floor_pad*(1.-smoothstep(.0,.072,age))
	var g := 3750. if not _wet else 1920.
	for i in BASE.size():
		var p := _p[i]
		var air := .967 if i in [TIP,CREST,TAIL] else .995
		var d := (p-_prior[i])*air
		d.y+=g*STEP*STEP
		_prior[i]=p
		_p[i]=p+d
	for iteration in 4:
		for j in LINKS.size():
			var edge:Array = LINKS[j]
			var a:int = edge[0]
			var b:int = edge[1]
			var d := _p[b]-_p[a]
			var error:Vector2 = d*((1.-_length[j]/maxf(.001,d.length()))*edge[2]/(INV[a]+INV[b]))
			_p[a]+=error*INV[a]
			_p[b]-=error*INV[b]
		_hinge(HIP,BREAST,NECK,1.15)
		_hinge(BREAST,NECK,HEAD,1.45)
		_hinge(NECK,HEAD,BILL,.86)
		_hinge(BILL,HEAD,WATTLE,.5)
		_hinge(BREAST,HIP,TAIL,.48)
		_hinge(BILL,HEAD,CREST,.68)
		_hinge(HEAD,CREST,TIP,.92)
		_hinge(BREAST,HIP,KNEE,1.18)
		_hinge(BREAST,HIP,FAR_KNEE,1.16)
		_hinge(KNEE,ANKLE,TOE,.62)
		_hinge(FAR_KNEE,FAR_ANKLE,FAR_TOE,.66)
		_hinge(HIP,BREAST,WING,1.55)
		_hinge(HIP,BREAST,FAR_WING,1.5)
		for i in BASE.size():
			if -_side*_p[i].x+RADIUS[i]>_wall:
				_p[i].x=-_side*(_wall-RADIUS[i])
			if _p[i].y+RADIUS[i]<=floor_y:continue
			var speed := _p[i]-_prior[i]
			_p[i].y=floor_y-RADIUS[i]
			# Nie dodawaj kolejnego impulsu za każdym przebiegiem rozwiązywania więzów.
			if speed.y>0.:
				_prior[i].x = _p[i].x-speed.x*.81
				_prior[i].y = _p[i].y+(speed.y*(.14+.24*_force) if speed.y>.82 else 0.)
				if i in [HEAD,BILL,HIP,BREAST] and _landed<0.:_landed=age

func _pose(v,point:Vector2,angle:float=0.,scale:float=1.):
	v.draw_set_transform(_origin+point*_unit,angle,Vector2.ONE*_unit*scale)

func _angle(a:int,b:int) -> float:
	return (BASE[b]-BASE[a]).angle_to(_drawn[b]-_drawn[a])

# Wycięcia mają wspólne współrzędne UV z pilotem w locie.
func _piece(v,cut:Array,pin:int,angle:float,tone:Color):
	_pose(v,_drawn[pin],angle)
	var shape := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in range(0,cut.size(),2):
		var q = Vector2(cut[i],cut[i+1])
		shape.append(q-BASE[pin])
		uv.append(q/Vector2(350,129))
	v.draw_polygon(shape,PackedColorArray([tone]),uv,v.birds[7])

func _limb(v,joints:Array,fill:Color,width:float):
	_pose(v,Vector2.ZERO)
	var path := PackedVector2Array()
	for i in joints:path.append(_drawn[i])
	v.draw_polyline(path,INK,width+6,true)
	v.draw_polyline(path,fill,width,true)

func _body(v,t:float):
	var body := _angle(HIP,BREAST)
	var face := _angle(HEAD,BILL)
	_piece(v,WING_CUT,FAR_WING,_angle(BREAST,FAR_WING),_color*.78)
	_limb(v,[HIP,FAR_KNEE,FAR_ANKLE],Color("#eb9100"),6)
	_piece(v,FOOT_CUT,FAR_ANKLE,_angle(FAR_ANKLE,FAR_TOE),Color("#f9dcad"))
	_limb(v,[HIP,KNEE,ANKLE],Color("#ffb600"),6)
	_piece(v,FOOT_CUT,ANKLE,_angle(ANKLE,TOE),Color.WHITE)
	_limb(v,[BREAST,NECK,HEAD],Color("#fffdf4")*_color,8)
	v.draw_line(_drawn[HIP],_drawn[HIP].lerp(_drawn[TAIL],.47),INK,11.,true)
	_piece(v,TAIL_CUT,TAIL,_angle(HIP,TAIL),Color.WHITE)
	_pose(v,_drawn[HIP],body)
	v._oval(18,-2,36,17,INK)
	v._oval(18,-2,32,14,_color)
	if _outfit>=0:Suits._piece(v,_outfit,false,Vector2(17,-3),.63)
	_piece(v,WING_CUT,WING,_angle(BREAST,WING),_color)
	# Tylko czubek grzebienia pozostaje za głową przy nagłej zmianie kierunku.
	_pose(v,Vector2.ZERO)
	var uv := PackedVector2Array()
	var points := PackedVector2Array()
	var root := _angle(HEAD,CREST)
	var tip := _angle(CREST,TIP)
	for i in range(0,COMB_CUT.size(),2):
		var q := Vector2(COMB_CUT[i],COMB_CUT[i+1])
		var a:Vector2 = _drawn[HEAD]+(q-BASE[HEAD]).rotated(root)
		var b:Vector2 = _drawn[CREST]+(q-BASE[CREST]).rotated(tip)
		points.append(a.lerp(b,1.-smoothstep(171,245,q.x)))
		uv.append(q/Vector2(350,129))
	v.draw_polygon(points,PackedColorArray([_color]),uv,v.birds[7])
	var knot := _drawn[HEAD]+Vector2(-8,26).rotated(face)
	v.draw_line(knot,_drawn[WATTLE],INK,14.,true)
	v.draw_line(knot,_drawn[WATTLE],Color("#f32230")*_color,8.,true)
	_piece(v,WATTLE_CUT,WATTLE,_angle(HEAD,WATTLE),_color)
	_piece(v,FACE_CUT,HEAD,face,_color)
	if _outfit>=0:Suits._piece(v,_outfit,true,Vector2(8,-6),.78)
	if t<.18 or _landed>=0. and t-_landed<.13:
		for pt in [Vector2(-3,0),Vector2(20,-8)]:
			v._oval(pt.x+8,pt.y,6,6,_color)
			v.draw_polyline(PackedVector2Array([pt+Vector2(-9,-4),pt+Vector2(8,3),pt+Vector2(-7,6)]),INK,3.,true)
	elif _landed>=0.:
		for i in 3:
			var a = (t-_landed)*9+i*TAU/3
			_pose(v,_drawn[HEAD]+Vector2(57*cos(a),-62+14*sin(a)),a,.65)
			v._poly([0,-19,5,-6,18,-8,8,3,13,16,0,9,-14,16,-8,2,-19,-7,-5,-6],Color("#ffdd45"),INK,2.4)

# Rozłamanie skrzydła w połowie atlasu, zerwanie linek, odpadnięcie silnika i ładunku.
func _debris(v,t:float):
	if _wet or t>.82:return
	Gear.prepare()
	var fade := 1.-smoothstep(.41,.82,t)
	for i in 4:
		var id:String = v.equip[maxi(1,i)]
		if id in ["none_boost","none_load"] or id not in Gear.cells:continue
		if i==3 and v.f.gear[3]=="none":continue
		var cell:Vector2i = Gear.cells[id]
		var clip := Gear.region(cell.y)
		var k:float = [.66,.66,.293,.22][i]/S
		var offset:Vector2 = [Vector2(-114,-170)*.66,Vector2(106,-170)*.66,
			Vector2(-75,-9),Vector2(8,24)][i]/S
		if i<2:
			clip.size.x*=.5
			clip.position.x+=i*clip.size.x
		var side := 1. if i%2 else -1.
		var part_size := Vector2(220 if i<2 else 440,260)*k
		var velocity := Vector2(side*(380.+_force*335.)+_kick*.38,-470.+i*95.)
		var p := _start+offset.rotated(_start_angle)+velocity*t+Vector2(0,1420*t*t)
		p.y=minf(-part_size.y*.2,p.y)
		_pose(v,p,_start_angle+side*(4.+i*1.6)*t,1.-.33*(1.-fade))
		v.draw_texture_rect_region(Gear.ATLASES[cell.x],Rect2(-part_size*.5,part_size),clip,Color(Color.WHITE,fade))
		if i<2:
			var bottom := part_size.y*.24
			v._line(-side*40,bottom,-side*68,bottom+78,Color(INK,fade),6)
			v._line(-side*40,bottom,-side*68,bottom+78,Color(Color.SILVER,fade),2)

func _flurry(v,t:float):
	var count := 5+roundi(_force*8.)
	for i in count:
		var r:float = v._rand(i+16)
		var pct := clampf((t-.05*r)/(.67+.34*r),0.,1.)
		var fade := 1.-smoothstep(.67,1.,pct)
		if pct<=0. or fade<=0.:continue
		var drift := Vector2((v._rand(i+31)-.5)*(540.+390.*_force)+_kick*.24,-360.-r*620.)
		var p := _start+drift*pct*(1.-.3*pct)+Vector2(24*sin(9*pct+i),870*pct*pct)
		p.y=minf(-8.,p.y)
		_pose(v,p,9.*r+6.*pct+sin(11*pct+i),.71+.61*r)
		var edge := Color(Color("#624949"),fade)
		v._poly([-15,10,-10,-1,-1,-8,14,-10,11,-4,4,0,9,0,3,5,-4,8],Color(_color,fade),edge,2.)
		v._line(-20,13,6,-5,edge,1.7)

func paint(v,shade:Color):
	var hit:Dictionary = v.f.contact
	var t:float = maxf(0.,v.f.crash-(.37 if hit.get("broken",false) else 0.))
	if _p.is_empty() or t<(_frame-1)*STEP-.0001:_begin(v,shade,hit)
	_origin.y = v.ground
	# Stały krok i interpolacja także na ekranach >120 Hz. Pauza nie dodaje czasu.
	while _frame*STEP<=t:_step()
	var alpha := 1.-(_frame*STEP-t)/STEP
	for i in BASE.size():_drawn[i]=_snapshot[i].lerp(_p[i],alpha)
	v._oval(_origin.x+_drawn[HIP].x*_unit,_origin.y,46,5,Color(.18,.11,.08,.2*(1.-smoothstep(42,500,-_drawn[HIP].y))))
	_debris(v,t)
	_body(v,t)
	_flurry(v,t)
	v._reset()
