extends Control

## Podgląd na stole w warsztacie. Wspólne modele i punkty mocowań
## z FlightView. Podwozie wyznacza miejsce stóp i wysokość drążka.
const Model = preload("res://render/GearModel.gd")
const Ink = preload("res://ui/rig/PilotInk.gd")
const Costumes = preload("res://render/Costumes.gd")
const Meta = preload("res://progression/Expeditions.gd")
const EDGE = Color("#241731")
const STEEL = Color("#91a1ac")
const TABLE_Y = 490.0
const NECK = Vector2(141, 169)
const KNOT = Vector2(207, 129)
const CREST = Vector2(279,87)
const HINGE = Vector2(253,98)
const SHOULDER = Vector2(112,173)
const WRIST = Vector2(224,220)

var _mounts={}
var _wheel_roll = 0.0
var _car: String
var _canopy: String
var _engine: String
var _cargo: String
var _deck: float
var _body = Node2D.new()
var _head = Node2D.new()
var _wing = Node2D.new()
var _pupils: Sprite2D
var _lids: Sprite2D
var _scarf: Node2D
var _torso = Node2D.new()
var _jaw = Node2D.new()
var _comb = Node2D.new()
var _sleeve = Node2D.new()
var _rear_leg: Array
var _front_leg: Array
var _arm: Array
var _time = 0.0
var _idle = 0.0
var _age = 2.0
var _action = ""
var _current = Vector4.ZERO
var _gaze = Vector2.RIGHT
var _target = Vector2.INF
var _lag = 0.0
var _turns: bool
var _hull: Rect2
var _height: float

func setup(u) -> void:
	size = Vector2(720, 500)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_car = u.gear(0).id
	_canopy = u.gear(1).id
	_engine = u.gear(2).id
	_cargo = u.gear(3).id
	if u.s.act==2:
		for id in [_car,_canopy,_engine,_cargo]:_mounts[id]=Model.Gear.mask(u.s,id)
	_turns = Model.ENDS.has(_canopy)
	# Pozycja toru to y=228 w lokalnym układzie modelu podwozia.
	var chassis_scale = Vector2(1.32, 1.32)
	_hull = Rect2(Vector2(360, TABLE_Y) - Vector2(220,228)*chassis_scale, Model.CELL*chassis_scale)
	_deck = _hull.position.y + Model.FOOT_Y[_car] * chassis_scale.y
	_height = 1.02 if _turns else 1.28
	var top = 36.0 if _turns else 20.0
	if _canopy in ["napkin", "bag", "duck", "cloth", "alba", "ray"]:
		top = 48.0
	_wing.position = Vector2(0, 7.0 - top * _height)
	_wing.scale.y = _height / (720.0 / Model.CELL.x)
	_wing.draw.connect(_paint_wing)
	add_child(_wing)

	var shade: String = Meta.SKINS[u.s.get("skin", 0)].shade
	var look=u.platform.visual(u.s)
	var dressed=Costumes.number(look)>=0
	if dressed:shade="#"+Costumes.tint(look).to_html(false)
	_assemble(u.s.act == 2 and not dressed, shade if shade != "#ffffff" else "#fffdf4")
	Costumes.fit_rig(self,look)
	set_process(u.s.motion)

func _assemble(polar: bool, shade: String) -> void:
	# Szerokie skrzynie mają wyższą podłogę niż deski i narty.
	# Pilot ugina nogi, ale za każdym razem staje w tym samym punkcie.
	_body.scale = Vector2(1.03, clampf((_deck - 96.0)/285.0, .84, 1.10))
	_body.position = Vector2(207, _deck + 3.0 - 285.0 * _body.scale.y)
	add_child(_body)
	_rear_leg = _limb(16, 7, Color("#fc9a10"))
	_front_leg = _limb(17, 8, Color("#ffbf06"))
	Ink.layer(_body,"feet",Ink.FEET,Rect2i(55,243,210,51))
	_arm = _limb(16, 7, Color("#d4cfc8"))
	_body.add_child(_head)
	if polar:
		_scarf = Node2D.new()
		_head.add_child(_scarf)
		Ink.layer(_scarf, "scarf", Ink.SCARF, Rect2i(68,111,150,43))
	Ink.layer(_head, "neck", Ink.HEAD, Rect2i(128,70,164,119), shade)
	_head.add_child(_comb)
	Ink.layer(_comb,"comb",Ink.COMB,Rect2i(62,0,240,142))
	_head.add_child(_jaw)
	Ink.layer(_jaw,"jaw",Ink.JAW,Rect2i(244,80,93,47))
	Ink.layer(_head, "face", Ink.FACE, Rect2i(233,38,157,92))
	_pupils = Ink.layer(_head, "pupils", Ink.EYES, Rect2i(284,63,50,30))
	_lids = Ink.layer(_head, "lids", Ink.BLINK, Rect2i(256,64,80,30))
	if polar:
		Ink.layer(_head, "cap", Ink.GOGGLES, Rect2i(227,9,108,95))
		Ink.layer(_head, "knot", Ink.KNOT, Rect2i(187,103,49,49))
	_body.add_child(_torso)
	Ink.layer(_torso, "body", Ink.BODY, Rect2i(13,116,158,92), shade)
	_body.add_child(_sleeve)
	Ink.layer(_sleeve,"sleeve",Ink.SLEEVE,Rect2i(90,144,144,94),shade)
	Ink.layer(_body, "grip", Ink.GRIP, Rect2i(184,198,181,54), shade)
	_pose(Vector4.ZERO, Vector2.RIGHT, false)

# Dwa obrysy kończyny dzielą położenie stawu. Długości kości wynikają z pozy
# spoczynkowej. Przy przysiadzie stopa zostaje na podwoziu, a dłoń na drążku.
func _limb(outline: int, inside: int, tone: Color) -> Array:
	var pair = []
	for i in 2:
		var line = Line2D.new()
		line.width = outline if i==0 else inside
		line.default_color = EDGE if i==0 else tone
		line.antialiased = true
		line.joint_mode = Line2D.LINE_JOINT_ROUND
		line.begin_cap_mode = Line2D.LINE_CAP_ROUND
		line.end_cap_mode = Line2D.LINE_CAP_ROUND
		line.points = PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
		_body.add_child(line)
		pair.append(line)
	return pair

func _bend(pair: Array, start: Vector2, end: Vector2, upper: float, lower: float) -> void:
	var link = end-start
	var d = link.length()
	var along = (upper*upper - lower*lower + d*d)/(2.0*d)
	var height = sqrt(maxf(0.0, upper*upper-along*along))
	var elbow = start + (link*along + Vector2(link.y,-link.x)*height)/d
	for line in pair:
		line.set_point_position(0,start)
		line.set_point_position(1,elbow)
		line.set_point_position(2,end)

func _pose(p: Vector4, eyes: Vector2, blink: bool) -> void:
	_torso.position = Vector2(p.x,p.y)
	_bend(_rear_leg,_torso.position+Vector2(142,174),Vector2(202,269),82,68)
	_bend(_front_leg,_torso.position+Vector2(110,176),Vector2(87,272),66,106)
	_bend(_arm,_torso.position+Vector2(145,162),Vector2(294,224),105,72)
	var sleeve = _torso.position + SHOULDER - WRIST
	_sleeve.rotation = (SHOULDER-WRIST).angle_to(sleeve)
	_sleeve.scale = Vector2.ONE*(sleeve.length()/(SHOULDER-WRIST).length())
	_sleeve.position = WRIST - (WRIST*_sleeve.scale).rotated(_sleeve.rotation)
	_head.rotation = deg_to_rad(p.z)
	_head.position = _torso.position + NECK - NECK.rotated(_head.rotation)
	_jaw.rotation = deg_to_rad(p.w)
	_jaw.position = HINGE - HINGE.rotated(_jaw.rotation)
	_jaw.visible = p.w>2.0
	# Grzebień i szalik podążają za ruchem głowy z małym opóźnieniem.
	var drift = clampf(_lag-_head.rotation,-.16,.16)
	_comb.rotation = .48*drift+.015*sin(_time*3.4)
	_comb.position = CREST-CREST.rotated(_comb.rotation)
	if _scarf != null:
		_scarf.rotation = .72*drift+.047*sin(_time*3.2)+.019*sin(_time*5.4)
		_scarf.position = KNOT - KNOT.rotated(_scarf.rotation)
	_lids.visible = blink
	_pupils.visible = not blink
	_pupils.position = Vector2(270.5,61.0) + eyes*Vector2(13.5,8.5)

func look_at_part(target: Vector2) -> void:
	if not is_processing() or _target==target:return
	_target = target
	_idle = 0.0

func react(action: String) -> void:
	if not is_processing():return
	# Zwykłe przesunięcie myszy nie przerywa reakcji na zakup lub wynik lotu.
	if action=="launch" and _age<.9:return
	_action = action
	_age = 0.0
	_idle = 0.0

static func _beat(t: float, start: float, peak: float, end: float) -> float:
	return smoothstep(start,peak,t)*(1.0-smoothstep(peak,end,t))

# Poza = przesunięcie tułowia w osi X i Y, skręt szyi i otwarcie dzioba w stopniach.
# Fazę przygotowania, akcent i wyhamowanie odmierzamy w sekundach.
func _gesture() -> Vector4:
	var dip = _beat(_age,0,.14,.31)
	var accent = _beat(_age,.17,.35,.81)
	var settle = _beat(_age,.5,.68,1.08)
	match _action:
		"equip0":return Vector4(5,15,12,0)*dip + Vector4(-3,-8,6,0)*accent + Vector4(5,10,9,0)*settle
		"equip1":return Vector4(1,10,5,0)*dip + Vector4(-5,-11,-13,15)*accent
		"equip2":return Vector4(-10,6,6,0)*dip + Vector4(16,-9,-8,19)*accent + Vector4(-3,4,2,0)*settle
		"equip3":return Vector4(11,10,12,0)*accent + Vector4(-2,-6,-5,9)*settle
		"upgrade0","launch":return Vector4(-6,-4,-5,0)*dip + Vector4(20,14,2,0)*accent + Vector4(7,3,-2,0)*settle
		"upgrade1":return Vector4(5,17,8,0)*dip + Vector4(-1,-18,-12,16)*accent
		"upgrade2":return Vector4(-5,-6,-9,21)*accent + Vector4(6,10,11,0)*settle
		"win":return Vector4(8,15,11,0)*dip + Vector4(-2,-18,-14,23)*accent + Vector4(3,-9,-5,17)*settle
		"poor":return Vector4(-9,-7,-5,16)*dip + Vector4(4,14,16,0)*accent + Vector4(-6,7,9,0)*settle
		"crash":return Vector4(10,21,15,0)*dip + Vector4(-9,-5,-9,12)*accent + Vector4(2,12,11,0)*settle
		"land":return Vector4(8,21,9,0)*dip + Vector4(-1,-7,-2,5)*accent + Vector4(3,4,4,0)*settle
	return Vector4.ZERO

func _process(dt: float) -> void:
	_time += dt
	if _action=="equip0" and _age<.8:
		_wheel_roll += dt*360.0*pow(1.0-_age/.8,2.0)
	_age += dt
	_idle += dt
	var gaze = Vector2.RIGHT
	var breath = sin(3.0*_time)
	var p = Vector4(1.7*sin(_time*1.6),2.3*breath,.97*breath,0)
	var cycle = fposmod(_time,8.8)
	var blink = absf(cycle-2.6)<.066 or absf(cycle-7.5)<.065 or absf(cycle-7.76)<.048
	if _age<1.08:
		p += _gesture()
		if _age<.76:
			match _action:
				"equip0","equip2":gaze=Vector2(-.84,.54)
				"equip1","upgrade1","win":gaze=Vector2(.6,-.8)
				"equip3","poor":gaze=Vector2(.6,.8)
		if _action=="crash":blink = blink or _age<.48
		if _action=="poor":blink = blink or (_age>.39 and _age<.78)
	elif _target.is_finite() and _idle<4.2:
		var origin = _body.position + _body.scale*Vector2(295,76)
		gaze = (_target-origin).normalized()
		p += Vector4(gaze.x*5,2*gaze.y,gaze.y*7,0)
	else:
		# Po dłuższej bezczynności ziewnięcie, dwa kiwnięcia i nagła pobudka.
		var t = fposmod(_idle,17.4)
		var peek = _beat(t,3.8,4.2,5.4)
		var yawn = _beat(t,9.3,9.93,10.81)
		var nap = smoothstep(10.21,11.3,t)*(1.0-smoothstep(13.25,13.43,t))
		var wake = _beat(t,13.28,13.5,14.4)
		p += Vector4(-4,-6,-7,0)*peek + Vector4(-5,-9,-10,24)*yawn
		p += Vector4(4,15,15+3*sin(5*t),0)*nap + Vector4(5,-13,-10,18)*wake
		gaze = Vector2(1.0-peek*.55,-.84*peek)
		blink = blink or (t>9.68 and t<13.32)
	# Wygładzenie przypisane do czasu, także przy przerwaniu ruchu myszą.
	_current = _current.lerp(p,1.0-exp(-24.0*dt))
	_gaze = _gaze.lerp(gaze,1.0-exp(-19.0*dt))
	_lag = lerpf(_lag,deg_to_rad(_current.z),1.0-exp(-8.0*dt))
	_pose(_current,_gaze,blink)
	if _turns or not _mounts.is_empty():_wing.queue_redraw()
	queue_redraw()

func _paint_wing() -> void:
	Model.paint(_wing, _canopy, Rect2(Vector2.ZERO, Model.CELL*(720.0/Model.CELL.x)), _time*3.6,false,_mounts,_time if is_processing() else -1.0)

func _brace(a: Vector2, b: Vector2, w: float = 6.0) -> void:
	draw_line(a,b,EDGE,w+7.0,true)
	draw_line(a,b,STEEL,w,true)
	draw_line(a,b,Color("#dfedf0"),1.7,true)

func _bolt(point: Vector2) -> void:
	draw_circle(point,9,EDGE,true,-1,true)
	draw_circle(point,5,Color("#ef9e27"),true,-1,true)
	draw_circle(point - Vector2(1,1),2,Color("#fff6d1"),true,-1,true)

func _draw() -> void:
	if _car.is_empty():
		return
	draw_set_transform(Vector2(360,TABLE_Y-2),0,Vector2(1,.052))
	draw_circle(Vector2.ZERO,343,Color("#451d2869"),true,-1,true)
	draw_set_transform(Vector2.ZERO)

	# Króćce pod skrzydłem w modelach mają wspólny rozstaw 164..288.
	var left = Vector2(164.0*720/440, _wing.position.y + 165.0*_height)
	var right = Vector2(288.0*720/440, left.y)
	var grip = _body.position + _body.scale*Vector2(348,225)
	_brace(left, Vector2(174,_deck+11))
	_brace(left, _body.position + _body.scale*Vector2(198,225), 4.5)
	_brace(right, grip)
	_brace(grip, Vector2(588,_deck+11))
	_bolt(grip)
	if _engine != "none_boost":
		_brace(Vector2(118,_deck-61), Vector2(150,_deck+16), 13)
		_brace(Vector2(190,_deck-55), Vector2(190,_deck+16), 13)
	if _cargo != "none_load":
		_brace(Vector2(599,_deck-56), Vector2(567,_deck+21), 14)

	# Podwozie stoi na stole. Po zmianie części koła jeszcze chwilę się toczą.
	var t = _time if is_processing() else -1.0
	Model.vehicle(self,_car,_hull,t,_wheel_roll,0,0,Transform2D.IDENTITY,0,_mounts)
	if _engine != "none_boost":
		Model.paint(self, _engine, Rect2(Vector2(7,_deck-148), Model.CELL*.58),0,false,_mounts,t)
	if _cargo != "none_load":
		var payload = "parasol_folded" if _cargo == "parasol" else _cargo
		Model.paint(self, payload, Rect2(Vector2(503,_deck-112), Model.CELL*.45),0,false,_mounts,t)
